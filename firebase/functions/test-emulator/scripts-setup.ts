/// The maintenance scripts run as they are run for real, as a command, against
/// the Firestore emulator and a stand-in for the other Google APIs.

import { execFile } from "node:child_process";
import { createServer } from "node:http";
import type { AddressInfo } from "node:net";
import { fileURLToPath } from "node:url";

export interface GoogleCall { path: string; body: any }
export interface GoogleAnswer { status: number; body?: object; /** Hangs up without an answer. */ drop?: boolean; /** Has to finish before the answer goes out. */ after?: Promise<unknown> }

/** A local server for every API but Firestore. [answer] plays Google, and
 * [providers] the sign-in methods of an account, which are not in the calls. */
export async function fakeGoogle(answer: (call: GoogleCall) => GoogleAnswer, providers: (uid: string) => string[] | null) {
  const calls: GoogleCall[] = [];
  const lookup = { status: 200 };
  const server = createServer((req, res) => {
    let raw = "";
    req.on("data", (chunk) => { raw += chunk; });
    req.on("end", async () => {
      const call = { path: `${req.method} ${req.url}`, body: raw === "" ? undefined : JSON.parse(raw) };
      if (call.path.endsWith("/accounts:lookup")) {
        const users = (call.body.localId as string[]).flatMap((localId) => {
          const linked = providers(localId);
          // As the real one: a guest has no providerUserInfo, and an account that is gone no entry.
          return linked === null ? [] : [{ localId, ...(linked.length === 0 ? {} : { providerUserInfo: linked.map((providerId) => ({ providerId })) }) }];
        });
        res.writeHead(lookup.status, { "Content-Type": "application/json" }).end(JSON.stringify({ users }));
        return;
      }
      calls.push(call);
      const { status, body = {}, drop, after } = answer(call);
      await after;
      if (drop) return void req.socket.destroy();
      res.writeHead(status, { "Content-Type": "application/json" }).end(JSON.stringify(body));
    });
  });
  await new Promise<void>((resolve) => server.listen(0, "127.0.0.1", resolve));
  return {
    calls,
    lookup,
    origin: `http://127.0.0.1:${(server.address() as AddressInfo).port}`,
    close: () => new Promise((resolve) => server.close(resolve)),
  };
}

/** The Firestore emulator, but the answer to a query that [spoil] picks breaks
 * off: its last document is missing and an error row follows, after a 200.
 * [before] runs ahead of each call. */
export async function breakingFirestore(spoil: (structuredQuery: any) => boolean, before?: (path: string) => Promise<unknown>) {
  const server = createServer((req, res) => {
    let raw = "";
    req.on("data", (chunk) => { raw += chunk; });
    req.on("end", async () => {
      await before?.(req.url!);
      const real = await fetch(`http://${process.env["FIRESTORE_EMULATOR_HOST"]}${req.url}`, {
        method: req.method!, headers: { Authorization: "Bearer owner", "Content-Type": "application/json" }, ...(raw === "" ? {} : { body: raw }),
      });
      let body = await real.text();
      if (req.url!.endsWith(":runQuery") && spoil(JSON.parse(raw).structuredQuery)) {
        const found = JSON.parse(body).filter((row: { document?: object }) => row.document !== undefined);
        body = JSON.stringify([...found.slice(0, -1), { error: { code: 503, message: "leak", status: "UNAVAILABLE" } }]);
      }
      res.writeHead(real.status, { "Content-Type": "application/json" }).end(body);
    });
  });
  await new Promise<void>((resolve) => server.listen(0, "127.0.0.1", resolve));
  return {
    env: { FIRESTORE_EMULATOR_HOST: `127.0.0.1:${(server.address() as AddressInfo).port}` },
    close: () => new Promise((resolve) => server.close(resolve)),
  };
}

/** Runs scripts/[name] and returns its exit code and everything it printed. */
export function run(name: string, args: string[], env: Record<string, string>): Promise<{ code: number; out: string }> {
  const script = fileURLToPath(new URL(`../scripts/${name}`, import.meta.url));
  return new Promise((resolve) => {
    execFile(process.execPath, [script, ...args], { env: { ...process.env, ...env } }, (error, stdout, stderr) => {
      resolve({ code: error === null ? 0 : Number(error.code ?? 1), out: stdout + stderr });
    });
  });
}
