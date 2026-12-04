# Deep links

A link such as `https://example.com/notes/42` opens the app on that page.
Routing is go_router's, so **every path in the app is already a deep link**,
and route guards still apply (a signed-out user is sent to sign-in first).

## Android (App Links) — on by default

`AndroidManifest.xml` has an `autoVerify` intent filter for
`https://${DEEP_LINK_HOST}`. Set the host per environment:

```json
// env/prod.json
"DEEP_LINK_HOST": "links.your-domain.com"
```

Then serve `https://links.your-domain.com/.well-known/assetlinks.json`:

```json
[{
  "relation": ["delegate_permission/common.handle_all_urls"],
  "target": {
    "namespace": "android_app",
    "package_name": "com.your.app",
    "sha256_cert_fingerprints": ["<release key SHA-256>"]
  }
}]
```

Get the fingerprint from Play Console → App integrity (Play signing), or
`keytool -list -v -keystore upload.jks`. Without the file, links still open
the app but Android asks which app to use.

Test: `adb shell am start -a android.intent.action.VIEW -d "https://links.your-domain.com/settings"`.

## iOS (Universal Links) — opt-in

Needs the **Associated Domains** capability on your Apple app id, so it is
not switched on in the template (unsigned and CI builds would fail):

1. Xcode → Runner → Signing & Capabilities → **+ Associated Domains** →
   `applinks:links.your-domain.com`.
2. Serve `https://links.your-domain.com/.well-known/apple-app-site-association`
   (no extension, `application/json`):

```json
{"applinks": {"details": [{"appIDs": ["TEAMID.com.your.app"], "components": [{"/": "/*"}]}]}}
```

## Custom schemes

`myapp://…` links are easy to hijack and show no fallback page; prefer the
https links above. If a partner needs one, add a second intent filter with
`android:scheme="myapp"` and `CFBundleURLTypes` in `Info.plist`.

## Notifications

Notification payloads that start with `/` open that route too — the same
router, see [notifications.md](notifications.md).
