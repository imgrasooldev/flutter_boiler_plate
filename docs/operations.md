# Building, releasing and running in production

## Environments without Gradle flavors

One command per environment, the same file Dart reads:

```sh
flutter run --dart-define-from-file=env/dev.json       # "Flutter Kit Dev",  com.flutterkit.template_app.dev
flutter run --dart-define-from-file=env/staging.json   # "… Staging",       ….stg
flutter run --dart-define-from-file=env/prod.json      # "Flutter Kit",     no suffix
```

`APP_NAME` and `APP_ID_SUFFIX` from the env file become the Android app
name and id suffix (see `android/app/build.gradle.kts`), so all three install
side by side. On iOS, set the bundle id and display name per scheme in Xcode
if you need side-by-side installs there too.

## Icons and splash

Replace the three pictures in `apps/template_app/assets/brand/`
(`icon.png` 1024², `icon_foreground.png` for Android adaptive icons,
`splash.png`), then:

```sh
dart run melos run brand
```

Icons come from `flutter_launcher_icons` (run as a global tool so it does
not fight the workspace's dependencies); the splash from
`tool/brand_splash.dart`.

## Versions

```sh
dart run melos run version:bump -- patch   # 1.2.3+7 → 1.2.4+8  (also: minor, major, build)
git commit -am "Release 1.2.4" && git tag v1.2.4 && git push --follow-tags
```

The build number always increases — stores refuse to reuse one.

## Signing (Android)

Create `apps/template_app/android/key.properties` (git-ignored):

```properties
storeFile=upload.jks
storePassword=…
keyAlias=upload
keyPassword=…
```

Without it, release builds are signed with debug keys so
`flutter run --release` still works.

## CI / CD

| Workflow          | When                         | What                                                     |
|-------------------|------------------------------|----------------------------------------------------------|
| `ci.yaml`         | every push / PR              | format, generated code, analyze, tests, APK + web build, secret scan |
| `integration.yaml`| main, weekly, on demand      | the real app on an Android emulator (`integration_test/`) |
| `release.yaml`    | tag `v*`                     | signed AAB + APK, web zip, unsigned iOS build → GitHub release |

Release secrets (all optional): `ANDROID_KEYSTORE_BASE64`,
`ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`.

## Crash reporting

`bootstrap` catches Flutter, async and bloc errors. Send them somewhere by
implementing `CrashReporter` (kit_core) — e.g. Sentry:

```dart
class SentryCrashReporter implements CrashReporter {
  @override
  Future<void> record(Object error, StackTrace stackTrace, {bool fatal = false}) =>
      Sentry.captureException(error, stackTrace: stackTrace);

  @override
  Future<void> setUser(String? id) async =>
      Sentry.configureScope((scope) => scope.setUser(id == null ? null : SentryUser(id: id)));

  @override
  void breadcrumb(String message) => Sentry.addBreadcrumb(Breadcrumb(message: message));
}
```

Then replace `NoopCrashReporter` in `main.dart`. Never send e-mails, names or
tokens — `AppLogger` already redacts tokens and passwords.

## Analytics

Screens are logged by `AnalyticsRouteObserver`. Swap `LoggingAnalytics` /
`NoopAnalytics` in `injector.dart` for a Firebase or PostHog adapter that
implements `Analytics`.
