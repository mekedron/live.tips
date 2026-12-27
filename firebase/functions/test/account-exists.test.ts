/// accountExists: "exists: false" and "signedOut: true" make the app remove a
/// Stripe key for good, so nothing else may ever look like one of them.

import { beforeEach, describe, expect, it, vi } from "vitest";

const records = new Set<string>();
/** "uid/deviceId" to the entry of that device. */
const devices = new Map<string, Record<string, unknown>>();
let devicesFail = false;
let allowed = true;
const quotaKeys: string[] = [];

vi.mock("../src/store", () => ({
  db: () => ({}),
  userRef: (_db: unknown, uid: string) => ({ get: async () => ({ exists: records.has(uid) }) }),
  deviceRef: (_db: unknown, uid: string, id: string) => ({
    get: async () => {
      if (devicesFail) throw new Error("firestore down");
      const entry = devices.get(`${uid}/${id}`);
      return { exists: entry !== undefined, get: (field: string) => entry?.[field] };
    },
  }),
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
  devices.clear();
  devicesFail = false;
  allowed = true;
  quotaKeys.length = 0;
  getUser.mockReset();
  vi.spyOn(console, "error").mockImplementation(() => {});
});

describe("accountExists", () => {
  it("needs no session, and says only whether the account is there", async () => {
    getUser.mockResolvedValue({ uid: UID, email: "casey@example.com", disabled: true });
    expect(await ask()).toEqual({ exists: true, signedOut: false });
  });

  it("is false only when the user and the record are both gone", async () => {
    refuse("auth/user-not-found");
    expect(await ask()).toEqual({ exists: false, signedOut: false });
    records.add(UID);
    expect(await ask()).toEqual({ exists: true, signedOut: false });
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

  describe("signedOut", () => {
    const DEVICE = "dev_0a1b2c3d4e5f60718293";
    const signedOut = async (deviceId: unknown = DEVICE) => (await ask({ uid: UID, deviceId })).signedOut;
    beforeEach(() => {
      getUser.mockResolvedValue({ uid: UID });
    });

    it("is true only for the device whose own entry says so", async () => {
      devices.set(`${UID}/${DEVICE}`, { revoked: true });
      expect(await signedOut()).toBe(true);
      expect(await signedOut("dev_other")).toBe(false);
      devices.set(`uid_other/${DEVICE}`, { revoked: true });
      devices.set(`${UID}/${DEVICE}`, { revoked: false });
      expect(await signedOut()).toBe(false);
    });

    it("needs a real true, not a missing entry or anything like it", async () => {
      expect(await signedOut()).toBe(false);
      for (const revoked of [undefined, null, "true", 1]) {
        devices.set(`${UID}/${DEVICE}`, { revoked, revokedAtMs: 5 });
        expect(await signedOut()).toBe(false);
      }
    });

    it("an entry that cannot be read is no answer", async () => {
      devicesFail = true;
      await expect(signedOut()).rejects.toThrow();
    });

    it("never builds a path from what is not a device id", async () => {
      devicesFail = true;
      expect((await ask()).signedOut).toBe(false);
      for (const id of [7, "", "a/b", "..", "x".repeat(65)]) expect(await signedOut(id)).toBe(false);
    });

    it("is not said about an account that is gone", async () => {
      devices.set(`${UID}/${DEVICE}`, { revoked: true });
      refuse("auth/user-not-found");
      expect(await ask({ uid: UID, deviceId: DEVICE })).toEqual({ exists: false, signedOut: false });
    });
  });

  it("has a quota per address, and keeps no readable address", async () => {
    allowed = false;
    await expect(ask()).rejects.toMatchObject({ code: "resource-exhausted" });
    expect(getUser).not.toHaveBeenCalled();
    expect(quotaKeys).toHaveLength(1);
    expect(quotaKeys[0]).not.toContain("203.0.113.7");
  });
});
