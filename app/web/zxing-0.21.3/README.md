# ZXing 0.21.3

Reads the QR code in the camera picture when live.tips runs in a browser. The
app loads it from here, never from another site: the page that loads it holds
Stripe keys. `lib/widgets/code_scanner.dart` names the file.

- **Package:** `@zxing/library` 0.21.3 from npm, file `umd/index.min.js`, unchanged
- **Source:** https://github.com/zxing-js/library
- **License:** Apache License 2.0, see `LICENSE`. The package's `package.json` says MIT.
- **SHA-256 of `index.min.js`:** `d7cc8f69dd70bdcf3ac00c9ae572bf2acb9f4132ba379c72df842e4db918652d`
- **npm integrity of the package:** `sha512-hZHqFe2JyH/ZxviJZosZjV+2s6EDSY0O24R+FQmlWZBZXP9IqMo7S3nb3+2LBWxodJQkSurdQGnqE7KXqrYgow==`

It is the version that `mobile_scanner` 7.2.0 expects. When that package is
updated, check `scriptUrl` in its `lib/src/web/zxing/zxing_barcode_reader.dart`
and give a new version a folder of its own, so that no browser keeps the old one.
`test/code_scanner_test.dart` holds the checksum too.
