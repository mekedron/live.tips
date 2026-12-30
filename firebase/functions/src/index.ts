/// live.tips relay on Firebase — function exports only; logic lives in the
/// per-surface modules. 2nd gen, europe-west1, Node 20.

import { setGlobalOptions } from "firebase-functions/v2";
import { onDocumentCreated, onDocumentDeleted, onDocumentWritten } from "firebase-functions/v2/firestore";
import { onCall, onRequest } from "firebase-functions/v2/https";
import { onSchedule } from "firebase-functions/v2/scheduler";
import { deleteAccountHandler } from "./account";
import { accountExistsHandler } from "./account-exists";
import { bandDeletedHandler } from "./band-delete";
import {
  claimJarHandler,
  createJarHandler,
  deleteJarHandler,
  jarSeenHandler,
  rotateJarSecretHandler,
  setJarRequestsHandler,
  updateJarProfileHandler,
} from "./jars";
import {
  collectLinkTokenHandler,
  confirmLinkCodeHandler,
  createLinkCodeHandler,
  readmitDeviceHandler,
  redeemLinkCodeHandler,
  revokeAllOtherDevicesHandler,
  keepSignInMethodHandler,
  removeSignInMethodHandler,
  revokeDeviceHandler,
} from "./devices";
import { IP_HASH_SALT, TURNSTILE_SECRET } from "./params";
import { sendTestPushHandler, sendTipPushHandler } from "./notifications";
import { scrubOldTipsHandler } from "./retention";
import { mintSessionTokenHandler } from "./session-token";
import { settleSetHandler } from "./set-settle";
import {
  expireJarsHandler,
  sweepAccountDeletionsHandler,
  sweepLinkCodesHandler,
  sweepPendingTipsHandler,
  sweepRateLimitsHandler,
} from "./sweeps";
import { stripeConnectHandler, stripeDisconnectHandler } from "./stripe-connect";
import { bandSecretsWrittenHandler } from "./stripe-custody";
import {
  stripeCatchUpHandler,
  stripeHookActivateHandler,
  stripeHookReserveHandler,
  stripeLinksSyncHandler,
} from "./stripe-hook";
import { stripeProxyHandler } from "./stripe-proxy";
import { stripeWebhookHandler } from "./stripe-webhook";
import { tipHandler } from "./tip";

setGlobalOptions({ region: "europe-west1", maxInstances: 10 });

// ---------------------------------------------------------------- fan surface

/** GET /t/:jarId (SSR tip page) + POST /t/:jarId/tips, via Hosting rewrite. */
export const tip = onRequest(
  { secrets: [TURNSTILE_SECRET, IP_HASH_SALT] },
  tipHandler,
);

// -------------------------------------------------------------- device surface

export const createJar = onCall({ cors: true, secrets: [IP_HASH_SALT] }, createJarHandler);
export const claimJar = onCall({ cors: true }, claimJarHandler);
export const updateJarProfile = onCall({ cors: true }, updateJarProfileHandler);
export const deleteJar = onCall({ cors: true }, deleteJarHandler);
export const rotateJarSecret = onCall({ cors: true }, rotateJarSecretHandler);
export const jarSeen = onCall({ cors: true }, jarSeenHandler);
/** Song requests (#64): library/config, open window, live queue state. */
export const setJarRequests = onCall({ cors: true }, setJarRequestsHandler);

// ------------------------------------- device management + QR add-device link

// Signed-in side of the handshake (A). Non-anonymous only for create.
export const createLinkCode = onCall({ cors: true }, createLinkCodeHandler);
export const confirmLinkCode = onCall({ cors: true }, confirmLinkCodeHandler);
// New-device side (B): unauthenticated, hence the salted per-IP quotas.
export const redeemLinkCode = onCall({ cors: true, secrets: [IP_HASH_SALT] }, redeemLinkCodeHandler);
export const collectLinkToken = onCall({ cors: true, secrets: [IP_HASH_SALT] }, collectLinkTokenHandler);
// Revocation: cooperative per-device flag, and the real (token) kill switch.
export const revokeDevice = onCall({ cors: true }, revokeDeviceHandler);
export const revokeAllOtherDevices = onCall({ cors: true }, revokeAllOtherDevicesHandler);
/** The Google and Apple accounts that open an account (sign-in-methods.ts). */
export const keepSignInMethod = onCall({ cors: true }, keepSignInMethodHandler);
export const removeSignInMethod = onCall({ cors: true }, removeSignInMethodHandler);
/** The way back for a device signed out by either, after a new sign-in with Google or Apple. */
export const readmitDevice = onCall({ cors: true }, readmitDeviceHandler);

// ------------------------------------------------------- account deletion ---
//
// The account, erased: every band, the relay jars behind the public tip pages,
// the sealed Stripe key AND the webhook endpoint on the artist's own account,
// the device registry, the link codes, the watermark — and the Auth user last.
// Guests included: the way out is the one door an unrecoverable account most
// needs. Fresh session required, fail-closed, resumable (see account.ts).
export const deleteAccount = onCall({ cors: true }, deleteAccountHandler);
/** Asked by the artist's other devices, which leave a deleted account and drop
 * its Stripe key. Unauthenticated, hence the salted per-IP quota. */
export const accountExists = onCall({ cors: true, secrets: [IP_HASH_SALT] }, accountExistsHandler);

/** The band's share of the same: whatever the client's own wipe does not reach
 * (the public tip page, the bell feed, the Stripe connection). Retried, because
 * nobody else would come back for a tip page that outlived its band. */
export const bandDeleted = onDocumentDeleted(
  { document: "users/{uid}/bands/{bandId}", retry: true },
  bandDeletedHandler,
);

// ----------------------------------------------- web sign-in bridge (Safari)

// The auth.live.tips bridge page (hosting-public/signin.html) finishes a
// redirect sign-in on its own origin — the only one where Firebase's redirect
// flow survives Safari's storage partitioning — and carries the session back
// to the app as a custom token. A caller mints only for the uid it already is.
export const mintSessionToken = onCall({ cors: true }, mintSessionTokenHandler);

// ------------------------------------------- cloud Stripe (key custody path)
//
// Cloud accounts, guests included, that connected before the key moved to the
// artist's devices. Their restricted key lives here — envelope-encrypted,
// KMS-wrapped — and the app reaches Stripe, its live feed included, through
// stripeProxy. No key is added any more: stripeConnect refuses. The local no-account
// mode never touches any of these functions: its key stays in the device
// keychain and talks to api.stripe.com directly, exactly as before.

export const stripeConnect = onCall({ cors: true }, stripeConnectHandler);
export const stripeProxy = onCall({ cors: true }, stripeProxyHandler);
export const stripeDisconnect = onCall({ cors: true }, stripeDisconnectHandler);
/** Seals any plaintext key that turns up in an account's own subtree: the
 * migration, and the guard against tabs on an old build (stripe-custody.ts).
 * Retried, because a KMS outage must not leave a readable key behind. */
export const bandSecretsWritten = onDocumentWritten(
  { document: "users/{uid}/bands/{bandId}/secrets/{docId}", retry: true },
  bandSecretsWrittenHandler,
);
// The other kind of connection: the key stays on the artist's devices, the app
// registers the webhook itself, and the server gets the signing secret only
// (stripe-hook.ts). Longer than the default, for a band with a long history.
export const stripeHookReserve = onCall({ cors: true }, stripeHookReserveHandler);
export const stripeHookActivate = onCall({ cors: true, timeoutSeconds: 120 }, stripeHookActivateHandler);
export const stripeLinksSync = onCall({ cors: true }, stripeLinksSyncHandler);
export const stripeCatchUp = onCall({ cors: true, timeoutSeconds: 120 }, stripeCatchUpHandler);
/** POST /stripe/webhook/:connectionId, via the Hosting rewrite. Public; the
 * per-connection Stripe signature is the authentication. */
export const stripeWebhook = onRequest(stripeWebhookHandler);

// ------------------------------------------------------------ sets and tips

/** Puts tips that arrived while the artist's device was offline into the set
 * that ran when they were paid (set-settle.ts). Longer than the default,
 * because each tip is a transaction of its own. */
export const settleSet = onCall({ cors: true, timeoutSeconds: 120 }, settleSetHandler);

// ------------------------------------------------------------- notifications

/** Push + bell feed for tips that arrive while no set is running
 * (notifications.ts). Deliberately no retry: a push lost to a transient FCM
 * outage still sits in the bell feed, and a banner that shows up late is
 * worse than one that never knocked. */
export const sendTipPush = onDocumentCreated(
  "users/{uid}/notifications/{noteId}",
  sendTipPushHandler,
);

/** The settings page's "Send test notification" — one real push through the
 * whole pipeline to the caller's own named device (notifications.ts). */
export const sendTestPush = onCall({ cors: true }, sendTestPushHandler);

// ------------------------------------------------------------------- cleanup

export const sweepPendingTips = onSchedule("every 10 minutes", sweepPendingTipsHandler);
export const expireJars = onSchedule("every day 03:00", expireJarsHandler);
export const sweepRateLimits = onSchedule("every 1 hours", sweepRateLimitsHandler);
// The QR handshake's short-lived state (linkCodes).
export const sweepLinkCodes = onSchedule("every 1 hours", sweepLinkCodesHandler);
// Deletions that were recorded and never finished — the artist may have no
// session left to retry with (the Auth user is the last thing to go).
export const sweepAccountDeletions = onSchedule("every 1 hours", sweepAccountDeletionsHandler);
/** Fan names and messages leave the tip history after 24 months (retention.ts).
 * A long timeout, because the first run has the whole backlog to walk. */
export const scrubOldTips = onSchedule(
  { schedule: "every day 04:00", timeoutSeconds: 540 },
  scrubOldTipsHandler,
);
