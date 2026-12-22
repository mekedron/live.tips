/// bandDeleted — users/{uid}/bands/{bandId} is gone, so everything that hangs
/// on the band goes too. The app wipes what it can reach (sessions, tips,
/// secrets); this takes the rest, for every app build in the field:
///
///  * the public tip page. A client that is offline from the relay, or has
///    lost the jar secret, leaves it up and taking money for nobody;
///  * the Stripe connection: endpoint, tip link, sealed key;
///  * anything left under the band's path;
///  * the band's entries in the bell feed.
///
/// THE BAND DOC DECIDES, not the event. Events arrive late, twice and up to a
/// day after a failure, and a band can come back under the same id: another
/// device's queued merge, or a resumed local-to-cloud upload, writes the doc
/// again. A band that exists keeps everything, so its absence is checked again
/// before each step.
///
/// The sources go first (tip page, Stripe), so that no new tip lands under a
/// path that has already been emptied.
///
/// Every step finds nothing to do on a second run, which is also what this
/// trigger meets after deleteAccount (account.ts) has removed the whole
/// account. It must create nothing there.
///
/// Log hygiene: no uid, no band id.

import type { DocumentReference, DocumentSnapshot, Firestore, Query } from "firebase-admin/firestore";
import type { FirestoreEvent } from "firebase-functions/v2/firestore";
import { purgeJar } from "./jars";
import { notificationsCol } from "./notifications";
import { db, holdsJar, jarRef, type JarDoc } from "./store";
import { clearConnectionTraces, tearDownConnection } from "./stripe-custody";
import { bandRef, type StripeConnectionDoc } from "./stripe-store";
import { isValidJarId } from "./validate";

type BandDeletedEvent = FirestoreEvent<DocumentSnapshot | undefined, { uid: string; bandId: string }>;

const BATCH = 250;

export async function bandDeletedHandler(event: BandDeletedEvent): Promise<void> {
  const { uid, bandId } = event.params;
  const firestore = db();
  const band = bandRef(firestore, uid, bandId);

  const steps: (() => Promise<void>)[] = [
    () => purgeBandJars(firestore, uid, bandId, event.data),
    () => tearDownBandConnections(firestore, uid, bandId),
    () => deleteSubcollections(firestore, band),
    () => deleteAll(firestore, notificationsCol(firestore, uid).where("bandId", "==", bandId)),
  ];
  for (const step of steps) {
    if ((await band.get()).exists) {
      console.log("bandDeleted: the band exists; nothing more is removed");
      return;
    }
    await step();
  }
}

/**
 * The jars routed to this band, plus the one the deleted doc named: a guest's
 * jar carries no ownerUid (RelayAuth.ownsJars), and one claimed without a band
 * carries no bandId.
 *
 * The named one is checked. The band doc is client-written and a jarId is
 * public (it is in the QR code), so without the check anyone could take down a
 * stranger's tip page by naming it on a band of their own.
 */
async function purgeBandJars(
  firestore: Firestore,
  uid: string,
  bandId: string,
  deleted: DocumentSnapshot | undefined,
): Promise<void> {
  const routed = await firestore.collection("jars")
    .where("ownerUid", "==", uid)
    .where("bandId", "==", bandId)
    .get();
  const jarIds = new Set(routed.docs.map((doc) => doc.id));

  const named = (deleted?.get("relayJar") as { jarId?: unknown } | undefined)?.jarId;
  if (typeof named === "string" && isValidJarId(named) && !jarIds.has(named)) {
    const jar = (await jarRef(firestore, named).get()).data() as JarDoc | undefined;
    if (jar !== undefined && jar.bandId == null && holdsJar(jar, uid)) jarIds.add(named);
  }
  for (const jarId of jarIds) await purgeJar(firestore, jarId);
}

/** Queried, not looked up through the pointer: a connection the pointer lost
 * still holds a sealed key and perhaps a live endpoint. */
async function tearDownBandConnections(firestore: Firestore, uid: string, bandId: string): Promise<void> {
  const connections = await firestore.collection("stripeConnections")
    .where("uid", "==", uid)
    .where("bandId", "==", bandId)
    .get();
  for (const snap of connections.docs) {
    await tearDownConnection(firestore, snap.id, snap.data() as StripeConnectionDoc, {
      deactivateLink: true,
      context: "bandDeleted",
    });
    await clearConnectionTraces(firestore, uid, bandId, snap.id);
  }
}

/** Collection by collection, never recursiveDelete(band): that would delete
 * the band doc as well, and with it a band recreated a moment ago. */
async function deleteSubcollections(firestore: Firestore, band: DocumentReference): Promise<void> {
  for (const collection of await band.listCollections()) await firestore.recursiveDelete(collection);
}

async function deleteAll(firestore: Firestore, query: Query): Promise<void> {
  for (;;) {
    const page = await query.limit(BATCH).get();
    if (page.empty) return;
    const batch = firestore.batch();
    for (const doc of page.docs) batch.delete(doc.ref);
    await batch.commit();
    if (page.size < BATCH) return;
  }
}
