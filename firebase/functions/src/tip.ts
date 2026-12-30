/// The fan-facing surface: GET /t/:jarId (SSR tip page) and
/// POST /t/:jarId/tips (validate → Turnstile → rate/dedupe → deliver → deep
/// link). One https function, routed here by the Hosting rewrite for /t/**.
/// Delivery forks on the jar's route (#71): a cloud-claimed jar writes the
/// tip into the owner's account directly; everything else queues pendingTips.
///
/// Log hygiene: nothing here logs names, messages, secrets, or headers.

import { randomUUID } from "node:crypto";
import type { Request } from "firebase-functions/v2/https";
import type { Response } from "express";
import { Timestamp, type Firestore } from "firebase-admin/firestore";
import { ipQuotaKey } from "./auth";
import { replaceUnchanged, transactOnBusy, unchanged } from "./busy";
import { HOSTING_HOPS, clientIp } from "./client-ip";
import { buildRedirectUrl } from "./deeplinks";
import { TIP_URL_BASE } from "./jars";
import { methodCurrency } from "./methods";
import { recordTipNotification } from "./notifications";
import { IP_HASH_SALT, TURNSTILE_SECRET, TURNSTILE_SITE_KEY } from "./params";
import {
  DAY_MS,
  DEDUPE_WINDOW_MS,
  MAX_PENDING,
  PENDING_TTL_MS,
  TIPS_PER_HOUR,
  TIPS_PER_IP_PER_HOUR,
  TIPS_PER_MINUTE,
  bumpQuota,
  db,
  dedupeSignature,
  isRouted,
  jarIsLive,
  jarRateRef,
  jarRef,
  type JarDoc,
  type PendingTipDoc,
  type RateDoc,
} from "./store";
import { relayTipWire, requestBumpFields, routedTipRef, unassigned } from "./tip-destination";
import { renderDemoPage, renderNotFoundPage, renderTipPage, requestsAreOpen, tipOffer, tipPageCsp } from "./tip-page";
import { verifyTurnstile } from "./turnstile";
import type { TipRequest } from "./types";
import { isValidJarId, parseJsonBody, validateTip } from "./validate";
import { waitingTips } from "./waiting-tips";

// Tip pages are served from the Hosting subdomain; the apex stays on Pages.
const CORS_ORIGINS = new Set(["https://tip.live.tips"]);

/** The app's demo-mode QR encodes this id (RelayJar.demo, TipJar.demo). It is
 * not a valid jarId, so it can never collide with a real jar. */
const DEMO_JAR_ID = "demo";

function sendJson(res: Response, data: unknown, status = 200, extra: Record<string, string> = {}): void {
  res
    .status(status)
    .set({ "Content-Type": "application/json; charset=utf-8", "Cache-Control": "no-store", ...extra })
    .send(JSON.stringify(data));
}

function sendHtml(res: Response, body: string, status: number): void {
  res
    .status(status)
    .set({
      "Content-Type": "text/html; charset=utf-8",
      "Content-Security-Policy": tipPageCsp(),
      "Cache-Control": "no-store",
      "Referrer-Policy": "no-referrer",
      "X-Content-Type-Options": "nosniff",
      "X-Robots-Tag": "noindex",
    })
    .send(body);
}

/** What an open page needs to catch up: prices, links and the song queue.
 *
 * Closed requests look the same whatever the reason — disabled config, lapsed
 * window, or a jar that never published one. No song data leaks out of an
 * ended sale; the page hides the whole section on open:false. */
function currentOffer(jar: JarDoc, now: number): Record<string, unknown> {
  const { profile, requestsConfig, requestsLive: live } = jar;
  const offer = tipOffer(profile, requestsConfig, live, jar, now);
  if (live === undefined || !requestsAreOpen(requestsConfig, live, now)) return { open: false, songs: [], offer };
  return {
    open: true,
    currency: live.currency ?? profile.currency,
    updatedAtMs: live.updatedAtMs,
    // `songs` can be missing: setJarRequests arms `open` at go-live before
    // the leader has published any queue. Never trust the stored shape.
    songs: Object.entries(live.songs ?? {}).map(([id, e]) => ({
      id,
      totalMinor: e.t,
      count: e.c,
      status: e.s,
    })),
    offer,
  };
}

/** A fan's tip as the account of the artist stores it. */
function accountTip(
  tip: TipRequest,
  // The currency the fan actually pays in — EUR for a Box, GBP for
  // Monzo — not the jar's. Same rule as on the queue path.
  currency: string,
  now: number,
  requestId: string,
): Record<string, unknown> & { id: string; currency: string } {
  // Tip.relayTip's id scheme: the doc id and the wire `id` are the same
  // string, so a racing writer overwrites instead of duplicating.
  const id = `relay_${requestId}`;
  const wire = relayTipWire({
    id,
    tsMs: now,
    method: tip.method,
    amountMinor: tip.amountMinor,
    currency,
    name: tip.name,
    message: tip.message,
    // Request tips carry which song was bought; the title is the
    // server's own config lookup, safe to hand the app verbatim.
    ...(tip.songId !== undefined && tip.songTitle !== undefined
      ? { songId: tip.songId, songTitle: tip.songTitle }
      : {}),
  }, now);
  return { ...wire, id, currency };
}

export async function tipHandler(req: Request, res: Response): Promise<void> {
  // The rewrite forwards the original path (/t/:jarId[/tips|/queue]); a direct
  // function-URL call carries the same suffix after the function name.
  const match = req.path.match(/\/t\/([^/]+?)(\/tips|\/queue)?\/?$/);
  if (!match) {
    sendHtml(res, renderNotFoundPage(), 404);
    return;
  }
  const jarId = match[1]!;
  const isTips = match[2] === "/tips";
  const isQueue = match[2] === "/queue";
  const now = Date.now();

  const firestore = db();

  // ------------------------------------------------------------- tip page
  if (!isTips && !isQueue && (req.method === "GET" || req.method === "HEAD")) {
    if (jarId === DEMO_JAR_ID) {
      sendHtml(res, renderDemoPage(), 200);
      return;
    }
    // Reject junk ids before they ever touch Firestore.
    if (!isValidJarId(jarId)) {
      sendHtml(res, renderNotFoundPage(), 404);
      return;
    }
    const snap = await jarRef(firestore, jarId).get();
    const jar = snap.data() as JarDoc | undefined;
    if (!jarIsLive(jar, now)) {
      sendHtml(res, renderNotFoundPage(), 404);
      return;
    }
    const page = renderTipPage(jar.profile, TURNSTILE_SITE_KEY.value(), jar.requestsConfig, jar.requestsLive, {
      routed: isRouted(jar),
      url: `${TIP_URL_BASE}${jarId}`,
      suggestedAmounts: jar.suggestedAmounts,
      stripeLink: jar.stripeLink,
    });
    sendHtml(res, page, 200);
    return;
  }

  // -------------------------------------------------------- request queue
  // Asked by an open tip page before a card payment and when the fan returns
  // to it, and every 15s once song requests have been open on it.
  // Unknown/expired/junk jars get the SAME HTML 404 the page itself serves:
  // a JSON "no such jar" here would be the enumeration oracle the page path
  // went out of its way not to be.
  if (isQueue && req.method === "GET") {
    if (!isValidJarId(jarId)) {
      sendHtml(res, renderNotFoundPage(), 404);
      return;
    }
    const snap = await jarRef(firestore, jarId).get();
    const jar = snap.data() as JarDoc | undefined;
    if (!jarIsLive(jar, now)) {
      sendHtml(res, renderNotFoundPage(), 404);
      return;
    }
    sendJson(res, currentOffer(jar, now));
    return;
  }

  if (isTips && req.method === "POST") {
    // The form is same-origin by construction; a foreign Origin is a bot.
    const origin = req.get("Origin");
    const self = `${req.protocol}://${req.get("host")}`;
    if (origin && origin !== self && !CORS_ORIGINS.has(origin) && !/^http:\/\/localhost(:\d+)?$/.test(origin)) {
      sendJson(res, { error: "forbidden" }, 403);
      return;
    }

    // Fails closed on a missing salt, like a missing Turnstile secret does:
    // the quota key is a salted hash of the IP, and an unsalted one would be
    // the IP itself in all but name. No salt, no tip accepted.
    const salt = IP_HASH_SALT.value();
    if (!salt) {
      sendJson(res, { error: "server misconfigured" }, 500);
      return;
    }

    // NOT req.ip: the Hosting-appended header entry is the only address a
    // client cannot write (see client-ip.ts).
    const ip = clientIp(req, HOSTING_HOPS);

    if (!isValidJarId(jarId)) {
      sendJson(res, { error: "not found" }, 404);
      return;
    }
    const ref = jarRef(firestore, jarId);
    const snap = await ref.get();
    const jar = snap.data() as JarDoc | undefined;
    if (!jarIsLive(jar, now)) {
      sendJson(res, { error: "not found" }, 404);
      return;
    }
    const profile = jar.profile;

    const body = parseJsonBody(req.rawBody);
    if (!body.ok) {
      sendJson(res, { error: body.error }, body.status);
      return;
    }

    // Song requests (#64) ride the same POST, marked by songId. They are only
    // sellable while the artist's app holds the window open: enabled config
    // AND an unexpired openUntilMs. Closed is a state, not a shape error —
    // 409, so a fan with a stale page gets "requests are closed" rather than
    // a validation complaint. Plain tips never enter this branch.
    if (body.value["songId"] !== undefined) {
      if (!requestsAreOpen(jar.requestsConfig, jar.requestsLive, now)) {
        sendJson(res, { error: "requests_closed" }, 409);
        return;
      }
    }

    // Request tips are priced HERE from the jar's own config (songId + votes
    // in, server-computed amountMinor out) — a fan-sent amount is rejected.
    const tip = validateTip(body.value, profile.currency, jar.requestsConfig);
    // A page that says what it showed can also take the current offer, and
    // then tells the fan what is new. The token is not spent yet.
    const refuse = (error: string, status: number) =>
      sendJson(res, { error, ...(body.value["shownCurrency"] !== undefined ? currentOffer(jar, now) : {}) }, status);
    if (!tip.ok) {
      refuse(tip.error, tip.status);
      return;
    }

    const { turnstileToken, ...tipRequest } = tip.value;
    const redirectUrl = buildRedirectUrl(profile, tipRequest);
    if (!redirectUrl) {
      refuse("method not available", 422);
      return;
    }

    if (!(await verifyTurnstile(turnstileToken, ip, TURNSTILE_SECRET.value()))) {
      sendJson(res, { error: "verification failed" }, 403);
      return;
    }

    // The per-IP quota spends only AFTER Turnstile has vouched for the
    // request: a junk POST must not consume the bucket of whatever address
    // it claims to be, or 120 of them naming a venue's NAT would 429 every
    // fan in the bar for the rest of the hour.
    const hourBucket = Math.floor(now / 3_600_000);
    const ipAllowed = await bumpQuota(
      firestore,
      ipQuotaKey(ip, salt, "tips"),
      hourBucket,
      TIPS_PER_IP_PER_HOUR,
      2 * 3_600_000,
    );
    if (!ipAllowed) {
      sendJson(res, { error: "too many requests" }, 429, { "Retry-After": "30" });
      return;
    }

    // The route (#71): ownerUid AND bandId on the jar doc, both written by
    // an {owned: true} claim (jars.ts). A routed jar's tip is written
    // straight into the account's own collections — the live session's tips
    // when a set runs, the relayTips archive otherwise (tip-destination.ts)
    // — no queue, no cap, no TTL: it is the artist's own history, and the
    // per-jar rate transaction below already bounds arrival. Everything
    // WITHOUT a complete route (local jars forever, cloud jars claimed
    // before #71 until their next claim backfills it) keeps the pendingTips
    // queue byte-for-byte.
    // The transaction reads the route: the page may have moved into an account
    // while Turnstile was asked.
    const requestId = randomUUID();
    const currency = methodCurrency(tipRequest.method, profile.currency);
    const tipOfAccount = accountTip(tipRequest, currency, now, requestId);
    const event: PendingTipDoc = {
      tsMs: now,
      method: tipRequest.method,
      amountMinor: tipRequest.amountMinor,
      // The currency the fan actually paid in — EUR for a Box, GBP for
      // Monzo — not the jar's. This is what the artist's device records.
      currency,
      name: tipRequest.name,
      message: tipRequest.message,
      // Request tips carry which song was bought; the title is the
      // server's own config lookup, safe to hand the app verbatim. Absent
      // keys (not undefined — Firestore refuses those) on plain tips.
      ...(tipRequest.songId !== undefined && tipRequest.songTitle !== undefined
        ? { songId: tipRequest.songId, songTitle: tipRequest.songTitle }
        : {}),
      // The sweep must happen even if the artist never comes back.
      expiresAt: Timestamp.fromMillis(now + PENDING_TTL_MS),
    };

    // Per-jar rate caps + 60s dedupe, atomically on private/rate. The tip
    // counters ride the same transaction: the jar snapshot above predates the
    // Turnstile round-trip by hundreds of milliseconds, so a read-modify-write
    // from it loses concurrent increments and can mis-reset tipsToday at
    // midnight — and a blind update against a since-deleted jar would throw
    // the whole batch, a 500 to a fan whose single-use Turnstile token is
    // already spent. The worker had all of this for free inside the DO's
    // single-threaded lock; the transaction restores it.
    const sig = dedupeSignature(tipRequest);
    // Where the last attempt stored the tip. Kept out here for the repeat after a
    // lost answer: the page may have moved since, the stored tip's route has not.
    let route: { uid: string; bandId: string } | null = null;
    const outcome = await transactOnBusy(firestore, async (tx) => {
      const snaps = await firestore.getAll(ref, jarRateRef(firestore, jarId));
      const [jarSnap, rateSnap] = [snaps[0]!, snaps[1]!];
      // Deleted mid-flight: nothing left to count on, and no rate doc to
      // resurrect under it. The fan still gets their payment link below.
      if (!jarSnap.exists) return "gone" as const;
      const fresh = jarSnap.data() as JarDoc;
      const rate = (rateSnap.data() as RateDoc | undefined) ?? {
        minute: 0, minuteCount: 0, hour: 0, hourCount: 0, recentSigs: [],
      };
      // Stored already, only the answer got lost: this is the repeat of
      // transactOnBusy, not a second tip. It counts nothing again.
      const own = rate.recentSigs.find((r) => r.id === requestId);
      if (own) return own.sig === sig ? ("ok" as const) : ("duplicate" as const);
      const ts = Date.now();
      const minute = Math.floor(ts / 60_000);
      const hour = Math.floor(ts / 3_600_000);
      if (rate.minute !== minute) { rate.minute = minute; rate.minuteCount = 0; }
      if (rate.hour !== hour) { rate.hour = hour; rate.hourCount = 0; }
      if (rate.minuteCount >= TIPS_PER_MINUTE || rate.hourCount >= TIPS_PER_HOUR) {
        return "limited" as const;
      }
      rate.recentSigs = rate.recentSigs.filter((r) => ts - r.tsMs < DEDUPE_WINDOW_MS);
      const duplicate = rate.recentSigs.some((r) => r.sig === sig);
      rate.minuteCount += 1;
      rate.hourCount += 1;
      // A duplicate leaves no signature: the window runs from the first tip.
      rate.recentSigs.push({ sig: duplicate ? "" : sig, tsMs: ts, id: requestId });
      if (!duplicate) {
        // Where the tip belongs is read through the transaction, unlike the
        // page: fans do not write it, so they do not wait for each other there,
        // and the set cannot end before the tip is stored in it.
        route = fresh.ownerUid != null && fresh.bandId != null ? { uid: fresh.ownerUid, bandId: fresh.bandId } : null;
        const place = route && await routedTipRef(firestore, route.uid, route.bandId, tipOfAccount.id, now, tx);
        const today = Math.floor(ts / DAY_MS);
        // Deliberately NOT lastSeenDay/expiresAt: a fan tip is not the
        // artist. The worker bumped the 90-day clock only while the artist's
        // device was connected ("a connected device is proof the artist is
        // active"); here that signal is jarSeen and the app's daily profile
        // re-push. Stamping it per tip would let anyone keep an abandoned
        // jar's URL alive forever (see expireJarsHandler).
        // A request tip on a ROUTED jar folds itself into the fan-page queue
        // right here (#71 Phase 3): requestsLive.songs is server-computed at
        // accept time, so /queue keeps counting with nobody leading. Riding
        // the same transaction as the counters means two racing fans can
        // never lose a bump to each other. Unrouted jars keep the leader-
        // published wholesale queue byte-for-byte. The bump lands wherever
        // the tip doc lands (session or archive) — the queue mirrors the
        // open sale window, not liveness.
        const bump = tipRequest.songId !== undefined && route !== null
          ? requestBumpFields(fresh.requestsLive, tipRequest.songId, tipRequest.amountMinor, ts)
          : null;
        tx.update(ref, {
          tipsTotal: fresh.tipsTotal + 1,
          tipsToday: fresh.tipsDay === today ? fresh.tipsToday + 1 : 1,
          tipsDay: today,
          ...(bump ?? {}),
        }, unchanged(jarSnap));
        // The tip and its vote in one step: requestsOfSet counts the votes of
        // a set from its tips, and finds both or neither.
        if (place) tx.set(place.ref, place.live ? tipOfAccount : unassigned(tipOfAccount, now));
        // Stored in here, too: the claim that connects the page (claimJar) takes
        // the waiting tips along, and must find this one or make it start again.
        else tx.create(waitingTips(ref).doc(requestId), event);
      }
      replaceUnchanged(tx, rateSnap, rate);
      return duplicate ? ("duplicate" as const) : ("ok" as const);
    });

    if (outcome === "limited") {
      sendJson(res, { error: "too many tips right now" }, 429, { "Retry-After": "30" });
      return;
    }

    if (outcome === "ok") {
      // Assigned inside the transaction, which TypeScript does not follow.
      const stored = route as { uid: string; bandId: string } | null;
      if (stored !== null) {
        // The bell feed + push (notifications.ts) — every tip; the device
        // showing the stage is skipped at fan-out. The tip is already safe
        // above; nothing here may take down the fan's response over a
        // notification.
        try {
          await recordTipNotification(firestore, stored.uid, stored.bandId, {
            tipId: tipOfAccount.id,
            amountMinor: tipRequest.amountMinor,
            currency,
            name: tipRequest.name,
            ...(tipRequest.songId !== undefined && tipRequest.songTitle !== undefined
              ? { songId: tipRequest.songId, songTitle: tipRequest.songTitle }
              : {}),
          }, now);
        } catch (e) {
          console.error("tip: notification write failed", e instanceof Error ? e.message : "");
        }
      } else {
        // Over the cap, the oldest goes: a tip that has been waiting an hour
        // is about to be swept anyway, and the one that just landed is the
        // one the artist is most likely still able to thank someone for.
        try {
          const queue = await waitingTips(ref).orderBy("tsMs").select().get();
          const overflow = queue.size - MAX_PENDING;
          if (overflow > 0) {
            const batch = firestore.batch();
            for (const doc of queue.docs.slice(0, overflow)) batch.delete(doc.ref);
            await batch.commit();
          }
        } catch (e) {
          // The tip is stored, and the sweep empties the queue anyway.
          console.error("tip: queue not trimmed", e instanceof Error ? e.message : "");
        }
      }
    }

    // A duplicate — or a jar deleted mid-flight — is accepted but not queued:
    // the sender learns nothing, the stage stays clean, and the fan still
    // gets their payment link.
    sendJson(res, { redirectUrl, queued: outcome === "ok" });
    return;
  }

  if (isTips || isQueue) {
    sendJson(res, { error: "method not allowed" }, 405);
    return;
  }
  sendHtml(res, renderNotFoundPage(), 405);
}
