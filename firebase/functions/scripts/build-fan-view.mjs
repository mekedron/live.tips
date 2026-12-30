// Makes the page behind "See it as a fan" in the app out of src/tip-page.ts:
// one file without a single request. Run it after every change of the tip page:
//
//   npm run build:fan-view
//
// test/fan-view.test.ts fails while the file in the app is an older one.
import { createHash } from "node:crypto";
import { writeFileSync } from "node:fs";
import { fileURLToPath, pathToFileURL } from "node:url";
import { build } from "esbuild";

const root = new URL("../", import.meta.url);
export const FAN_VIEW_FILE = fileURLToPath(new URL("../../app/assets/fan_view/index.html", root));

const sha = (text) => `'sha256-${createHash("sha256").update(text, "utf8").digest("base64")}'`;

async function bundle(options) {
  const result = await build({
    absWorkingDir: fileURLToPath(root),
    bundle: true,
    write: false,
    legalComments: "none",
    ...options,
  });
  return result.outputFiles[0].text;
}

export async function buildFanView() {
  // The page's own script, for its place in the policy.
  const node = await bundle({
    stdin: { contents: 'export { _inlineScriptForTests } from "./src/tip-page";', resolveDir: fileURLToPath(root) },
    platform: "node",
    format: "esm",
  });
  const { _inlineScriptForTests: pageScript } = await import(
    `data:text/javascript;base64,${Buffer.from(node).toString("base64")}`
  );
  const script = (
    await bundle({
      entryPoints: ["fan-view/entry.js"],
      format: "iife",
      minify: true,
      // iOS 15 is the oldest one the app runs on.
      target: ["safari15", "chrome90"],
      plugins: [
        {
          // Only the server's policy needs it.
          name: "no-crypto",
          setup(b) {
            b.onResolve({ filter: /^node:crypto$/ }, () => ({ path: "crypto", namespace: "none" }));
            b.onLoad({ filter: /.*/, namespace: "none" }, () => ({ contents: "export const createHash = null;" }));
          },
        },
      ],
    })
  ).trim();
  const policy = [
    "default-src 'none'",
    `script-src ${sha(script)} ${sha(pageScript)}`,
    "style-src 'unsafe-inline'",
    "base-uri 'none'",
    "form-action 'none'",
  ].join("; ");
  return `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta http-equiv="Content-Security-Policy" content="${policy}">
<meta name="viewport" content="width=device-width, initial-scale=1">
</head>
<body>
<script type="application/json" id="data">null</script>
<script>${script}</script>
</body>
</html>
`;
}

if (import.meta.url === pathToFileURL(process.argv[1] ?? "").href) {
  writeFileSync(FAN_VIEW_FILE, await buildFanView());
}
