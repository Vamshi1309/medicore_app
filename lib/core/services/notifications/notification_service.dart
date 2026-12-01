import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:frontend/core/services/notifications/device_registration_repository.dart';
import 'package:frontend/core/services/notifications/local_notification_service.dart';
import 'package:frontend/core/services/notifications/notification_logger.dart';
import 'package:frontend/core/services/notifications/notification_payload.dart';

/// Coordinates Firebase Cloud Messaging for the app.
///
/// Lifecycle:
/// * [init] once at app start: listeners and launch-tap handling. Safe to call
///   repeatedly.
/// * [activate] after login: asks for permission and registers the device.
/// * [deactivate] on logout or session expiry: unregisters the device and
///   clears the tray, so the next user of a shared phone gets nothing.
///
/// Taps from every source (system tray, foreground local notification, cold
/// start) are delivered as [NotificationPayload]s on [taps].
class NotificationService {
  NotificationService({
    required FirebaseMessaging messaging,
    required LocalNotificationService localNotifications,
    required DeviceRegistrationRepository registrations,
    Stream<RemoteMessage>? onMessage,
    Stream<RemoteMessage>? onMessageOpenedApp,
  }) : _messaging = messaging,
       _local = localNotifications,
       _registrations = registrations,
       _onMessage = onMessage ?? FirebaseMessaging.onMessage,
       _onMessageOpenedApp =
           onMessageOpenedApp ?? FirebaseMessaging.onMessageOpenedApp;

  final FirebaseMessaging _messaging;
  final LocalNotificationService _local;
  final DeviceRegistrationRepository _registrations;
  final Stream<RemoteMessage> _onMessage;
  final Stream<RemoteMessage> _onMessageOpenedApp;

  final _taps = StreamController<NotificationPayload>.broadcast();
  final _subscriptions = <StreamSubscription<dynamic>>[];

  Future<void>? _initFuture;
  Future<void>? _activateFuture;
  bool _active = false;

  Stream<NotificationPayload> get taps => _taps.stream;

  /// Whether a user session currently receives notifications.
  bool get isActive => _active;

  Future<void> init() => _initFuture ??= _init();

  Future<void> _init() async {
    try {
      await _local.init();
    } catch (e) {
      notificationLog('Local notifications init failed', e);
    }

    _subscriptions
      ..add(_onMessage.listen(_handleForegroundMessage))
      ..add(_onMessageOpenedApp.listen((m) => _emitTap(m.data)))
      ..add(_local.taps.listen(_emit))
      ..add(
        _messaging.onRegistered.listen(
          _handleRegistered,
          onError: (Object e) => notificationLog('Registration error', e),
        ),
      );

    await _handleLaunchTap();
  }

  /// Starts receiving notifications for the logged-in user.
  Future<void> activate() {
    if (_active) return _activateFuture ?? Future.value();
    _active = true;
    return _activateFuture = _activate();
  }

  Future<void> _activate() async {
    await init();

    final AuthorizationStatus status;
    try {
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      status = settings.authorizationStatus;
    } catch (e) {
      notificationLog('Permission request failed', e);
      return;
    }

    if (status == AuthorizationStatus.denied) {
      notificationLog('Permission denied');
      return;
    }
    if (!_active) return; // Logged out while the dialog was open.

    try {
      await _messaging.register();
    } catch (e) {
      // e.g. no Google Play services or offline; FCM retries on next start.
      notificationLog('Device registration failed', e);
    }
  }

  /// Current permission status, e.g. to show a "notifications are off" hint.
  Future<AuthorizationStatus> permissionStatus() async =>
      (await _messaging.getNotificationSettings()).authorizationStatus;

  /// Stops notifications for the current user. Safe to call repeatedly.
  Future<void> deactivate() async {
    final wasActive = _active;
    _active = false;
    _activateFuture = null;

    await _guard('Clearing tray', _local.cancelAll);
    if (!wasActive && await _registrations.current() == null) return;

    await _guard('Unregister', _messaging.unregister);
    await _guard('Removing registration', _registrations.remove);
  }

  Future<void> dispose() async {
    for (final s in _subscriptions) {
      await s.cancel();
    }
    _subscriptions.clear();
    await _taps.close();
  }

  Future<void> _handleLaunchTap() async {
    try {
      final initial = await _messaging.getInitialMessage();
      if (initial != null) {
        _emitTap(initial.data);
        return;
      }
      final local = await _local.launchPayload();
      if (local != null) _emit(local);
    } catch (e) {
      notificationLog('Reading launch notification failed', e);
    }
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    if (!_active) return;
    try {
      await _local.show(message);
    } catch (e) {
      notificationLog('Showing foreground notification failed', e);
    }
  }

  Future<void> _handleRegistered(String installationId) async {
    if (!_active) return;
    await _guard(
      'Saving registration',
      () => _registrations.save(installationId),
    );
    notificationLog('Device registered');
  }

  void _emitTap(Map<String, dynamic> data) =>
      _emit(NotificationPayload.fromData(data));

  void _emit(NotificationPayload payload) {
    if (!_taps.isClosed) _taps.add(payload);
  }

  Future<void> _guard(String label, Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      notificationLog('$label failed', e);
    }
  }
}
