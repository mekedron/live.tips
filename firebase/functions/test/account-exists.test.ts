/// accountExists: "false" makes the app remove a Stripe key for good, so every
/// answer of the sign-in service but one has to be something else.

import { beforeEach, describe, expect, it, vi } from "vitest";

const records = new Set<string>();
let allowed = true;
const quotaKeys: string[] = [];

vi.mock("../src/store", () => ({
  db: () => ({}),
  userRef: (_db: unknown, uid: string) => ({ get: async () => ({ exists: records.has(uid) }) }),
  bumpQuota: async (_db: unknown, key: string) => {
    quotaKeys.push(key);
    return allowed;
  },
  ACCOUNT_CHECKS_PER_IP_PER_HOUR: 600,
}));
vi.mock("../src/params", () => ({ IP_HASH_SALT: { value: () => "test-salt" } }));
const getUser = vi.fn<(uid: string) => Promise<object>>();
vi.mock("firebase-admin/auth", () => ({ getAuth: () => ({ getUser }) }));

import { accountExistsHandler } from "../src/account-exists";

const UID = "Zk3mUid0000000000000000000aa";
const ask = (data: unknown = { uid: UID }) =>
  accountExistsHandler({
    data, rawRequest: { headers: { "x-forwarded-for": "203.0.113.7" } },
  } as never);
const refuse = (code: string) => getUser.mockRejectedValue(Object.assign(new Error(code), { code }));

beforeEach(() => {
  records.clear();
  allowed = true;
  quotaKeys.length = 0;
  getUser.mockReset();
  vi.spyOn(console, "error").mockImplementation(() => {});
});

describe("accountExists", () => {
  it("needs no session, and says only whether the account is there", async () => {
    getUser.mockResolvedValue({ uid: UID, email: "casey@example.com", disabled: true });
    expect(await ask()).toEqual({ exists: true });
  });

  it("is false only when the user and the record are both gone", async () => {
    refuse("auth/user-not-found");
    expect(await ask()).toEqual({ exists: false });
    records.add(UID);
    expect(await ask()).toEqual({ exists: true });
  });

  it.each(["auth/internal-error", "auth/insufficient-permission", "auth/network-request-failed", "app/invalid-credential"])(
    "%s is no answer", async (code) => {
      refuse(code);
      await expect(ask()).rejects.toMatchObject({ code: "unavailable" });
    });

  it("an error without a code is no answer", async () => {
    getUser.mockRejectedValue(new Error("boom"));
    await expect(ask()).rejects.toMatchObject({ code: "unavailable" });
  });

  it("refuses what is not a uid, before it asks anybody", async () => {
    for (const uid of [undefined, 7, "", "a/b", "..", "x".repeat(129)]) {
      await expect(ask({ uid })).rejects.toMatchObject({ code: "invalid-argument" });
    }
    expect(getUser).not.toHaveBeenCalled();
  });

  it("has a quota per address, and keeps no readable address", async () => {
    allowed = false;
    await expect(ask()).rejects.toMatchObject({ code: "resource-exhausted" });
    expect(getUser).not.toHaveBeenCalled();
    expect(quotaKeys).toHaveLength(1);
    expect(quotaKeys[0]).not.toContain("203.0.113.7");
  });
});
