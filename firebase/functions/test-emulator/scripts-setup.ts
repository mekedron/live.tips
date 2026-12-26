/// The maintenance scripts run as they are run for real, as a command, against
/// the Firestore emulator and a stand-in for the other Google APIs.

import { execFile } from "node:child_process";
import { createServer } from "node:http";
import type { AddressInfo } from "node:net";
import { fileURLToPath } from "node:url";

export interface GoogleCall { path: string; body: any }
export interface GoogleAnswer { status: number; body?: object; /** Hangs up without an answer. */ drop?: boolean; /** Has to finish before the answer goes out. */ after?: Promise<unknown> }

/** A local server for every API but Firestore. [answer] plays Google. */
export async function fakeGoogle(answer: (call: GoogleCall) => GoogleAnswer) {
  const calls: GoogleCall[] = [];
  const server = createServer((req, res) => {
    let raw = "";
    req.on("data", (chunk) => { raw += chunk; });
    req.on("end", async () => {
      const call = { path: `${req.method} ${req.url}`, body: raw === "" ? undefined : JSON.parse(raw) };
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
    origin: `http://127.0.0.1:${(server.address() as AddressInfo).port}`,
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
