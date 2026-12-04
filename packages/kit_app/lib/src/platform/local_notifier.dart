import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:kit_core/kit_core.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// [Notifier] backed by `flutter_local_notifications` (Android, iOS, macOS).
///
/// Use [LocalNotifier.create]: on other platforms it returns a
/// [NoopNotifier], so callers never check the platform themselves.
class LocalNotifier implements Notifier {
  new _(this._plugin, this._channel);

  /// [channelName] is what Android shows in the app's notification settings.
  static Future<Notifier> create({
    String channelId = 'general',
    String channelName = 'General',
  }) async {
    final supported =
        !kIsWeb &&
        const {
          TargetPlatform.android,
          TargetPlatform.iOS,
          TargetPlatform.macOS,
        }.contains(defaultTargetPlatform);
    if (!supported) return const NoopNotifier();

    tz_data.initializeTimeZones();
    final notifier = LocalNotifier._(
      FlutterLocalNotificationsPlugin(),
      AndroidNotificationDetails(channelId, channelName),
    );
    const darwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await notifier._plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: darwin,
        macOS: darwin,
      ),
      onDidReceiveNotificationResponse: (response) =>
          notifier._taps.add(response.payload),
    );
    return notifier;
  }

  final FlutterLocalNotificationsPlugin _plugin;
  final AndroidNotificationDetails _channel;
  final _taps = StreamController<String?>.broadcast();

  NotificationDetails get _details => NotificationDetails(
    android: _channel,
    iOS: const DarwinNotificationDetails(),
    macOS: const DarwinNotificationDetails(),
  );

  @override
  Stream<String?> get taps => _taps.stream;

  @override
  Future<bool> hasPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return await android.areNotificationsEnabled() ?? false;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    final macos = _plugin
        .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin
        >();
    final options =
        await ios?.checkPermissions() ?? await macos?.checkPermissions();
    return options?.isEnabled ?? false;
  }

  @override
  Future<bool> requestPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    final macos = _plugin
        .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin
        >();
    final granted =
        await ios?.requestPermissions(alert: true, badge: true, sound: true) ??
        await macos?.requestPermissions(alert: true, badge: true, sound: true);
    return granted ?? false;
  }

  @override
  Future<void> show({
    required int id,
    required String title,
    String? body,
    String? payload,
  }) => _plugin.show(
    id: id,
    title: title,
    body: body,
    notificationDetails: _details,
    payload: payload,
  );

  @override
  Future<void> schedule({
    required int id,
    required DateTime at,
    required String title,
    String? body,
    String? payload,
  }) => _plugin.zonedSchedule(
    id: id,
    // An absolute instant: correct whatever the device's time zone.
    scheduledDate: tz.TZDateTime.from(at.toUtc(), tz.UTC),
    title: title,
    body: body,
    payload: payload,
    notificationDetails: _details,
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
  );

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);
}
