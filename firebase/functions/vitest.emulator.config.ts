import { defineConfig } from "vitest/config";

// The scenarios of test-emulator/, against the auth, Firestore and functions
// emulators. Run with `npm run test:emulator`, which starts them.
export default defineConfig({
  test: {
    include: ["test-emulator/**/*.test.ts"],
    testTimeout: 60_000,
    hookTimeout: 60_000,
  },
});
