# Store compliance

Google Play and the App Store reject apps for the same handful of reasons.
The kit covers each one; this page lists what to **replace before the first
release**.

## Checklist before submitting

- [ ] `PRIVACY_POLICY_URL` and `TERMS_URL` in `env/prod.json` point to your
      real pages (they show in Settings → About and in the store listing).
- [ ] `ios/Runner/PrivacyInfo.xcprivacy` lists the data your app collects
      (see below).
- [ ] Play Console → **Data safety** form and App Store Connect → **App
      Privacy** match that manifest.
- [ ] Server implements `DELETE /v1/auth/me` ([backend contract](backend-contract.md)).
- [ ] Play Console → **Account deletion URL**: a web page explaining how to
      delete an account (required even though the app has the button).
- [ ] Every permission has an explanation before the system dialog (below).
- [ ] `APP_STORE_ID` set in `env/prod.json` if the review module is kept.

## Account deletion

Apps with sign-in must let users delete their account from inside the app.
Settings → Account → **Delete account** asks for confirmation, calls
`DELETE /v1/auth/me`, wipes the local database (`wipeDatabase`) and signs
out. Offline apps have no account, so the button only exists with a server.

The local database is also wiped when a **different person** signs in on the
same phone, so nobody sees the previous user's notes. The same person
signing in again keeps unsynced work.

## Privacy manifest (iOS)

`ios/Runner/PrivacyInfo.xcprivacy` declares:

- **Tracking:** none.
- **Collected data:** email address, linked to the user, for app
  functionality (sign-in). Remove it for offline-only apps; add entries for
  anything else you collect (name, photos, location, purchases…).
- **Required-reason APIs** used by the kit's plugins: `UserDefaults`
  (CA92.1, shared_preferences), file timestamps (C617.1) and disk space
  (E174.1, path_provider / file picking).

Third-party SDKs (Firebase, Sentry…) ship their own manifests; Xcode merges
them.

## Consent for analytics and crash reports

Nothing is sent until the user opts in: Settings → Privacy has two switches,
stored by `PrivacyConsent`. `ConsentAnalytics` and `ConsentCrashReporter`
wrap whatever adapter you register, so screens never check consent
themselves. If your privacy policy allows opt-out instead (outside the EU),
default the switches to `true` in `PrivacyConsent.load`.

## Permissions

Ask with `askPermission` (`lib/app/permissions/`): first the app's own
explanation, then the system dialog, and if it was refused for good, an
offer to open Settings. See [permissions.md](permissions.md).

## Ratings

The review module asks for a rating only after the app has been installed
for 3 days, after 5 happy moments, at most every 120 days — and the store
decides whether the dialog actually appears. Settings → Feedback always
opens the store page. Never offer rewards for ratings (both stores forbid it).

## Licences

Settings → About → **Open-source licences** lists every package (Flutter's
`showLicensePage`), as the licences of most packages require.
