/// The return half of the web sign-in bridge (hosting-public/signin.html).
///
/// Safari partitions cross-origin iframe storage, so Firebase's redirect
/// sign-in can only complete on the authDomain origin (auth.live.tips) — not
/// on the app's own origin (live.tips). The bridge page signs in there and
/// carries the session across origins as a custom token minted here.
///
/// Anonymous callers are allowed on purpose: a guest account upgrading itself
/// (linkWithRedirect on the bridge) has to bring its OWN session along, and
/// that session is anonymous by definition. A caller can only ever mint a
/// token for the uid it is already signed in as — this grants nothing new.
///
/// A caller that came straight from Google or Apple gets that noted in its token,
/// with the time of the sign-in. The app's session says only "custom", and
/// readmitDevice (devices.ts) has to know. Only Firebase's own word about the
/// provider counts: a note in the caller's token is never passed on.

import { CallableRequest, HttpsError } from "firebase-functions/v2/https";
import { getAuth } from "firebase-admin/auth";
import { requireFreshSession } from "./devices";
import { isGoogleOrApple } from "./linkcodes";
import { db } from "./store";

export async function mintSessionTokenHandler(
  request: CallableRequest,
): Promise<{ token: string }> {
  const auth = request.auth;
  if (!auth) {
    throw new HttpsError("unauthenticated", "Sign in before requesting a session token.");
  }
  // Revocation watermark, callable-side like every other minting surface
  // (devices.ts). Without it a stolen (revoked) session could redeem the
  // custom token minted here into a session whose auth_time and refresh token
  // both POSTDATE the watermark — laundering a ≤1h ID-token window into
  // permanent, post-watermark re-entry and defeating the kill switch for good.
  // The legitimate caller is a fresh sign-in on the bridge (auth_time = now),
  // which clears the watermark trivially; only a pre-watermark session is
  // refused. requireFreshSession returns early when the account has no
  // watermark, so nothing that never revoked pays anything.
  await requireFreshSession(db(), auth.uid, request);
  const signedInWith = auth.token.firebase?.sign_in_provider;
  const signedInAtS = auth.token.auth_time;
  const token = isGoogleOrApple(signedInWith) && typeof signedInAtS === "number"
    ? await getAuth().createCustomToken(auth.uid, { signedInWith, signedInAtS })
    : await getAuth().createCustomToken(auth.uid);
  return { token };
}
