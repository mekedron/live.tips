/// The emulator's throwaway wrapper must not be reachable in production.

import { afterEach, describe, expect, it, vi } from "vitest";
import { isLocalDemo, kmsKeyWrapper } from "../src/kms";
import { openSecret, sealSecret } from "../src/stripe-crypto";

afterEach(() => vi.unstubAllEnvs());

describe("isLocalDemo", () => {
  it("needs the emulator AND a demo project", () => {
    expect(isLocalDemo({ FUNCTIONS_EMULATOR: "true", GCLOUD_PROJECT: "demo-livetips" })).toBe(true);
    // Production, production with a stray variable, the emulator on the real project.
    expect(isLocalDemo({ GCLOUD_PROJECT: "livetips-app" })).toBe(false);
    expect(isLocalDemo({ FUNCTIONS_EMULATOR: "true", GCLOUD_PROJECT: "livetips-app" })).toBe(false);
    expect(isLocalDemo({ GCLOUD_PROJECT: "demo-livetips" })).toBe(false);
    expect(isLocalDemo({ FUNCTIONS_EMULATOR: "true" })).toBe(false);
  });
});

describe("kmsKeyWrapper", () => {
  it("seals and opens locally in a demo project, and uses Cloud KMS otherwise", async () => {
    vi.stubEnv("FUNCTIONS_EMULATOR", "true");
    vi.stubEnv("GCLOUD_PROJECT", "demo-livetips");
    const wrapper = kmsKeyWrapper();
    expect(wrapper.kmsKeyName).toBe("local-demo");
    expect(await openSecret(await sealSecret("whsec_x", wrapper), wrapper)).toBe("whsec_x");

    vi.stubEnv("GCLOUD_PROJECT", "livetips-app");
    expect(kmsKeyWrapper().kmsKeyName).toContain("projects/livetips-app/");
  });
});
