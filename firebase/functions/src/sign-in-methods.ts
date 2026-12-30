/// The Google and Apple accounts that open an account.
///
/// private/security.signInMethods holds the ones the artist kept in "Sign out
/// everywhere else". An account without that field takes every sign-in that
/// Firebase takes. With it, a session that comes straight from Google or Apple needs
/// an entry of its own. A session from a token of ours was judged when the token was
/// made.

import type { DecodedIdToken, UserInfo, UserRecord } from "firebase-admin/auth";
import type { DocumentSnapshot } from "firebase-admin/firestore";
import { HttpsError } from "firebase-functions/v2/https";

export type MethodKind = "google" | "apple";

/** No dots in the names of the kinds: a dot in a field name is a path. */
const PROVIDER_OF: Record<MethodKind, "google.com" | "apple.com"> = {
  google: "google.com",
  apple: "apple.com",
};
export const providerOf = (kind: MethodKind) => PROVIDER_OF[kind];

export function kindOf(provider: unknown): MethodKind | null {
  if (provider === "google.com") return "google";
  return provider === "apple.com" ? "apple" : null;
}

/** An entry of the list. [id] is the id Firebase has for the Google or Apple account. */
export interface KeptMethod {
  id: string;
  /** Since when it counts, in whole seconds as auth_time does. */
  sinceMs: number;
}
export type KeptMethods = Partial<Record<MethodKind, KeptMethod>>;

export interface Method { kind: MethodKind; id: string }
export interface LinkedMethod extends Method { email?: string }

/** The entry of a method that counts from [nowMs] on. */
export const keptSince = (id: string, nowMs: number): KeptMethod =>
  ({ id, sinceMs: Math.floor(nowMs / 1000) * 1000 });

export const keptMethods = (security: DocumentSnapshot): KeptMethods | undefined =>
  security.get("signInMethods") as KeptMethods | undefined;

/** The id of a Google or Apple account that Firebase put into the session's token. */
export function idInToken(token: DecodedIdToken | undefined, kind: MethodKind): string | undefined {
  const ids = token?.firebase?.identities?.[providerOf(kind)] as unknown;
  const id = Array.isArray(ids) ? (ids[0] as unknown) : undefined;
  return typeof id === "string" ? id : undefined;
}

/**
 * Whether the way a session signed in still opens the account. The twin of
 * methodHolds() in firestore.rules: both have to give the same answer.
 *
 * The id in a token follows the account's linked methods whenever Firebase
 * refreshes it, and auth_time never moves. So auth_time tells whether the session
 * began before the entry did.
 */
export function methodHolds(security: DocumentSnapshot, token: DecodedIdToken | undefined): boolean {
  const kept = keptMethods(security);
  if (kept === undefined) return true;
  const provider = token?.firebase?.sign_in_provider;
  if (provider === "custom") return true;
  const kind = kindOf(provider);
  const entry = kind === null ? undefined : kept[kind];
  return entry !== undefined
    && idInToken(token, kind!) === entry.id
    && typeof token?.auth_time === "number"
    && token.auth_time * 1000 >= entry.sinceMs;
}

/** A refusal the app tells apart by its reason. */
export function refusal(
  reason: "method-off" | "methods-changed" | "no-method-left" | "in-use" | "own-session",
): HttpsError {
  return new HttpsError(reason === "method-off" ? "unauthenticated" : "failed-precondition", reason, { reason });
}

/** The Google and Apple accounts linked at Firebase. */
export function linkedMethods(user: UserRecord): LinkedMethod[] {
  return user.providerData.flatMap((info: UserInfo) => {
    const kind = kindOf(info.providerId);
    return kind === null ? [] : [{ kind, id: info.uid, ...(info.email ? { email: info.email } : {}) }];
  });
}

/** Whether [method], which is linked, opens the account. */
export const opens = (method: Method, kept: KeptMethods | undefined): boolean =>
  kept === undefined || kept[method.kind]?.id === method.id;

export function requireKind(value: unknown): MethodKind {
  if (value === "google" || value === "apple") return value;
  throw new HttpsError("invalid-argument", "kind must be google or apple");
}

export function requireMethodId(value: unknown): string {
  if (typeof value === "string" && value.length > 0 && value.length <= 256) return value;
  throw new HttpsError("invalid-argument", "id is required");
}

/** What the artist answered for each linked account. Undefined from an app that does not ask. */
export function requireChoice(value: unknown): { keep: Method[]; remove: Method[] } | undefined {
  if (value === undefined || value === null) return undefined;
  const { keep, remove } = value as { keep?: unknown; remove?: unknown };
  const list = (part: unknown): Method[] => {
    if (!Array.isArray(part)) throw new HttpsError("invalid-argument", "methods needs keep and remove");
    return part.map((entry: unknown) => {
      const { kind, id } = (entry ?? {}) as { kind?: unknown; id?: unknown };
      return { kind: requireKind(kind), id: requireMethodId(id) };
    });
  };
  const choice = { keep: list(keep), remove: list(remove) };
  const kinds = [...choice.keep, ...choice.remove].map((m) => m.kind);
  if (new Set(kinds).size !== kinds.length) {
    throw new HttpsError("invalid-argument", "one answer for each kind");
  }
  return choice;
}
