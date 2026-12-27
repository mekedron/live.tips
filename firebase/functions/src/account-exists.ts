/// accountExists: whether an account is still there, asked by a device that
/// may have no session left to ask with. "false" is what lets the app remove
/// the account's Stripe key from that device, which cannot be undone, so it is
/// said only when both are true:
///
///  - the sign-in service answered, and has no such user. deleteAccount
///    (account.ts) removes the user last, so a deletion that is only half done
///    still counts as an account;
///  - the account's record is gone, too. A user that disappeared in any other
///    way, like by hand in the console, is no deletion.
///
/// Everything else is an error, and the app keeps the key and asks again later.
///
/// Unauthenticated on purpose: a deleted account has no session, and the SDKs
/// report a deleted user and an ended session with the same error. A uid is
/// random and says nothing about anybody, and neither does the answer. Quota
/// per salted IP hash. Log hygiene: no uid.

import { getAuth } from "firebase-admin/auth";
import { HttpsError, type CallableRequest } from "firebase-functions/v2/https";
import { bumpIpQuota } from "./devices";
import { dataObject } from "./jars";
import { ACCOUNT_CHECKS_PER_IP_PER_HOUR, db, userRef } from "./store";

const UID = /^[A-Za-z0-9_-]{1,128}$/;

export async function accountExistsHandler(request: CallableRequest): Promise<{ exists: boolean }> {
  const uid = dataObject(request)["uid"];
  if (typeof uid !== "string" || !UID.test(uid)) {
    throw new HttpsError("invalid-argument", "uid is required");
  }
  const firestore = db();
  await bumpIpQuota(firestore, request, "account-exists", ACCOUNT_CHECKS_PER_IP_PER_HOUR);
  try {
    await getAuth().getUser(uid);
    return { exists: true };
  } catch (e) {
    const code = (e as { code?: string }).code;
    if (code !== "auth/user-not-found") {
      console.error("accountExists: the sign-in service did not answer", code);
      throw new HttpsError("unavailable", "not known right now");
    }
  }
  return { exists: (await userRef(firestore, uid).get()).exists };
}
