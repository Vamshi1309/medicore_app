import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:frontend/core/services/notifications/notification_payload.dart';

/// Shows FCM messages that arrive while the app is in the foreground
/// (Android does not display those on its own) and reports taps on them.
class LocalNotificationService {
  LocalNotificationService([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  /// Must match `default_notification_channel_id` in AndroidManifest.xml so
  /// background (system-shown) and foreground notifications share settings.
  static const channel = AndroidNotificationChannel(
    'medicore_default',
    'MediCore notifications',
    description: 'Appointment, report and prescription updates',
    importance: Importance.high,
  );

  /// Monochrome status-bar icon in android/app/src/main/res/drawable.
  static const _androidIcon = 'ic_stat_notification';

  final _taps = StreamController<NotificationPayload>.broadcast();
  Future<void>? _initFuture;

  Stream<NotificationPayload> get taps => _taps.stream;

  Future<void> init() => _initFuture ??= _init();

  Future<void> _init() async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(_androidIcon),
        // Permission is requested by FirebaseMessaging after login.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: _onResponse,
    );

    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  }

  /// Payload of the local notification that launched the app, if any.
  Future<NotificationPayload?> launchPayload() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    return NotificationPayload.tryDecode(details.notificationResponse?.payload);
  }

  Future<void> show(RemoteMessage message) async {
    final title = message.notification?.title ?? message.data['title'];
    final body = message.notification?.body ?? message.data['body'];
    if (title == null && body == null) return;

    await _plugin.show(
      id: _idFor(message),
      title: title?.toString(),
      body: body?.toString(),
      payload: NotificationPayload.fromData(message.data).encode(),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          channelDescription: channel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: _androidIcon,
          // Hide medical content on a secure lock screen.
          visibility: NotificationVisibility.private,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
    );
  }

  /// Removes every notification from the tray, e.g. on logout.
  Future<void> cancelAll() => _plugin.cancelAll();

  Future<void> dispose() => _taps.close();

  void _onResponse(NotificationResponse response) {
    final payload = NotificationPayload.tryDecode(response.payload);
    if (payload != null && !_taps.isClosed) _taps.add(payload);
  }

  /// Stable id per message so a re-delivered message replaces itself.
  int _idFor(RemoteMessage message) =>
      (message.messageId ?? DateTime.now().toIso8601String()).hashCode &
      0x7fffffff;
}
