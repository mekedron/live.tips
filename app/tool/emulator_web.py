#!/usr/bin/env python3
"""Serves the web app against the Firebase emulators, sign-in included.

    (cd ../firebase/functions && npm run emulator)
    flutter build web --debug \\
        --dart-define=LIVETIPS_EMULATOR_HOST=127.0.0.1 \\
        --dart-define=LIVETIPS_AUTH_BRIDGE=http://localhost:8090/signin
    tool/emulator_web.py            # http://localhost:8090/

It has to be --debug and localhost: anywhere else firebase_auth restores a
session from production before the emulator is set, and signs you out at every
reload. index.html is served with the emulator's address for every account slot:
firebase_auth keeps it per tab, and a tab without it would ask production about
the account and so sign out all the others.

/signin stands in for firebase/hosting-public/signin.html: it signs in made-up
Google or Apple accounts at the auth emulator. Another port on the command
line gives another origin, so a second "device" with its own storage.
"""
import functools
import http.server
import pathlib
import sys

WEB = pathlib.Path(__file__).resolve().parent.parent / 'build' / 'web'

SIGNIN = b"""<!doctype html><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Emulator sign-in</title>
<body style="font:18px system-ui;padding:24px"><h1>Emulator sign-in</h1>
<script>
const AUTH = 'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:';
const MINT = 'http://127.0.0.1:5001/demo-livetips/europe-west1/mintSessionToken';
const req = JSON.parse(new URLSearchParams(location.hash.slice(1)).get('req') || 'null');
const post = async (url, body, token) => {
  const res = await fetch(url, {method: 'POST', body: JSON.stringify(body), headers: {
    'Content-Type': 'application/json', ...(token && {Authorization: `Bearer ${token}`})}});
  const json = await res.json();
  if (!res.ok || json.errorMessage) {
    throw json.error?.details?.reason ? {reason: json.error.details.reason}
        : /ALREADY_LINKED|EMAIL_EXISTS/.test(json.errorMessage || json.error?.message)
            ? {reason: 'auth/credential-already-in-use'}
            : new Error(JSON.stringify(json));
  }
  return json;
};
const finish = (answer) => location.replace(`${req.return.split('#')[0]}#signin=${
  encodeURIComponent(JSON.stringify({v: 1, state: req.state, ...answer}))}`);
const signIn = async (name) => {
  const guest = req.linkToken && await post(`${AUTH}signInWithCustomToken?key=demo`,
    {token: req.linkToken, returnSecureToken: true});
  const domain = name.startsWith('hidden') ? 'privaterelay.appleid.com' : 'example.com';
  const id = {sub: name, email: `${name}@${domain}`, email_verified: true, name};
  const user = await post(`${AUTH}signInWithIdp?key=demo`, {
    ...(guest && {idToken: guest.idToken}),
    postBody: `id_token=${encodeURIComponent(JSON.stringify(id))}&providerId=${req.provider}.com`,
    requestUri: 'http://localhost', returnSecureToken: true});
  const linked = guest && {linkedId: name};
  try {
    const {result} = await post(MINT, {data: {}}, user.idToken);
    finish({token: result.token, ...linked});
  } catch (e) {
    if (!guest || !e.reason) throw e;
    finish({token: req.linkToken, ...linked, mintError: e.reason});
  }
};
for (const name of req ? ['artist-a', 'artist-b', 'artist-c', 'artist-d', 'hidden-e'] : []) {
  const button = document.createElement('button');
  button.textContent = name;
  button.style = 'font:inherit;display:block;margin:12px 0;padding:12px 24px';
  button.onclick = () => signIn(name).catch(
    (e) => e.reason ? finish({error: e.reason}) : alert(e));
  document.body.append(button);
}
if (!req) document.body.append('Open the app and choose a sign-in there.');
</script>
"""


EMULATOR = b"""<head><script>
for (const app of ['[DEFAULT]', ...Array.from({length: 50}, (_, k) => `acct_slot_${k}`)])
  sessionStorage.setItem(`${app}-firebaseEmulatorOrigin`, 'http://127.0.0.1:9099');
</script>"""


class Handler(http.server.SimpleHTTPRequestHandler):
    def do_GET(self):
        path = self.path.split('?')[0]
        if path == '/signin':
            page = SIGNIN
        elif path in ('/', '/index.html'):
            page = (WEB / 'index.html').read_bytes().replace(b'<head>', EMULATOR, 1)
        else:
            return super().do_GET()
        self.send_response(200)
        self.send_header('Content-Type', 'text/html')
        self.end_headers()
        self.wfile.write(page)

    def end_headers(self):
        self.send_header('Cache-Control', 'no-store')
        super().end_headers()

    def log_message(self, *args):
        pass


if __name__ == '__main__':
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 8090
    print(f'http://localhost:{port}/', flush=True)
    http.server.ThreadingHTTPServer(
        ('127.0.0.1', port),
        functools.partial(Handler, directory=WEB)).serve_forever()
