# Background sync (hybrid apps)

While the app is open, `SyncEngine` syncs on a timer, after every local
change and the moment the connection comes back. `BackgroundSync` adds a
fourth trigger: **the app is closed**.

```dart
await BackgroundSync.schedule(config); // in main(); no-op unless hybrid on Android/iOS
```

* **Android** — WorkManager, about once an hour, only with a network,
  survives reboots. Nothing to configure.
* **iOS** — BGTaskScheduler. The system decides when (often overnight or
  when charging); treat it as a bonus, not a schedule. Already configured:
  `kit.sync` in `Info.plist` (`BGTaskSchedulerPermittedIdentifiers`,
  `UIBackgroundModes`) and in `AppDelegate.swift`.
* **Web / desktop** — not supported; they sync while open.

The background isolate runs `configureDependencies(..., background: true)`:
the same repositories, outbox and adapters as the app, but no timers,
listeners or config refresh. It runs one sync, closes the database and
returns success or failure (failure → the OS retries with backoff).

Testing on Android: run the app once in hybrid mode, then
`adb shell cmd jobscheduler run -f <your.app.id> 999` or wait for the job.
