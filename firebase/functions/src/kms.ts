/// The real Cloud KMS KeyWrapper. One symmetric key wraps every DEK; the
/// functions' service account holds cryptoKeyEncrypterDecrypter on that key
/// and NOTHING here ever holds key material beyond the call (see
/// stripe-crypto.ts for the envelope scheme and README.md for the exact
/// `gcloud` setup + IAM).
///
/// The key resource defaults to
///   projects/<project>/locations/europe-west1/keyRings/livetips/cryptoKeys/stripe-secrets
/// and can be overridden with the KMS_KEY_RESOURCE string param (emulators,
/// staging). Fail closed: no resolvable project, no wrapper — the callers
/// refuse the request rather than store anything unencrypted.

import { createCipheriv, createDecipheriv, createHash, randomBytes } from "node:crypto";
import { KeyManagementServiceClient } from "@google-cloud/kms";
import { defineString } from "firebase-functions/params";
import type { KeyWrapper } from "./stripe-crypto";

export const KMS_KEY_RESOURCE = defineString("KMS_KEY_RESOURCE", { default: "" });

let client: KeyManagementServiceClient | null = null;

function kmsClient(): KeyManagementServiceClient {
  if (client === null) client = new KeyManagementServiceClient();
  return client;
}

/** The key resource the runtime should use, or null when unresolvable. */
export function resolveKmsKeyName(): string | null {
  const override = KMS_KEY_RESOURCE.value();
  if (override) return override;
  const project = process.env["GCLOUD_PROJECT"] ?? process.env["GOOGLE_CLOUD_PROJECT"] ?? "";
  if (!project) return null;
  return `projects/${project}/locations/europe-west1/keyRings/livetips/cryptoKeys/stripe-secrets`;
}

/**
 * Whether this process is the local functions emulator running a demo project.
 *
 * Production fails both halves. Only the emulator sets FUNCTIONS_EMULATOR. And
 * GCLOUD_PROJECT is the project that was deployed to, livetips-app: the
 * Firebase CLI refuses to take that name from an .env file. So one variable set
 * by mistake is not enough to get here.
 */
export function isLocalDemo(env: NodeJS.ProcessEnv = process.env): boolean {
  return env["FUNCTIONS_EMULATOR"] === "true" && (env["GCLOUD_PROJECT"] ?? "").startsWith("demo-");
}

/**
 * There is no Cloud KMS in the emulator. A demo project wraps with a key anyone
 * can read here, which protects nothing and is not meant to. Its envelopes
 * carry their own kmsKeyName and do not open anywhere else.
 */
function localDemoWrapper(): KeyWrapper {
  const key = createHash("sha256").update("live.tips emulator, not a secret").digest();
  return {
    kmsKeyName: "local-demo",
    async wrap(dek: Buffer): Promise<Buffer> {
      const iv = randomBytes(12);
      const cipher = createCipheriv("aes-256-gcm", key, iv);
      const body = Buffer.concat([cipher.update(dek), cipher.final()]);
      return Buffer.concat([iv, cipher.getAuthTag(), body]);
    },
    async unwrap(wrapped: Buffer): Promise<Buffer> {
      const decipher = createDecipheriv("aes-256-gcm", key, wrapped.subarray(0, 12));
      decipher.setAuthTag(wrapped.subarray(12, 28));
      return Buffer.concat([decipher.update(wrapped.subarray(28)), decipher.final()]);
    },
  };
}

export function kmsKeyWrapper(): KeyWrapper {
  if (isLocalDemo()) return localDemoWrapper();
  const kmsKeyName = resolveKmsKeyName();
  if (!kmsKeyName) throw new Error("KMS key resource is not configured");
  return {
    kmsKeyName,
    async wrap(dek: Buffer): Promise<Buffer> {
      const [res] = await kmsClient().encrypt({ name: kmsKeyName, plaintext: dek });
      if (!res.ciphertext) throw new Error("KMS returned no ciphertext");
      return Buffer.from(res.ciphertext as Uint8Array);
    },
    async unwrap(wrapped: Buffer): Promise<Buffer> {
      const [res] = await kmsClient().decrypt({ name: kmsKeyName, ciphertext: wrapped });
      if (!res.plaintext) throw new Error("KMS returned no plaintext");
      return Buffer.from(res.plaintext as Uint8Array);
    },
  };
}
