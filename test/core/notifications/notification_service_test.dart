import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/services/notifications/device_registration_repository.dart';
import 'package:frontend/core/services/notifications/local_notification_service.dart';
import 'package:frontend/core/services/notifications/notification_payload.dart';
import 'package:frontend/core/services/notifications/notification_service.dart';
import 'package:mocktail/mocktail.dart';

class _MockMessaging extends Mock implements FirebaseMessaging {}

class _MockLocal extends Mock implements LocalNotificationService {}

class _MockRegistrations extends Mock implements DeviceRegistrationRepository {}

class _FakeRemoteMessage extends Fake implements RemoteMessage {}

NotificationSettings _settings(AuthorizationStatus status) =>
    NotificationSettings(
      authorizationStatus: status,
      alert: AppleNotificationSetting.enabled,
      announcement: AppleNotificationSetting.notSupported,
      badge: AppleNotificationSetting.enabled,
      carPlay: AppleNotificationSetting.notSupported,
      lockScreen: AppleNotificationSetting.enabled,
      notificationCenter: AppleNotificationSetting.enabled,
      showPreviews: AppleShowPreviewSetting.always,
      timeSensitive: AppleNotificationSetting.notSupported,
      criticalAlert: AppleNotificationSetting.notSupported,
      sound: AppleNotificationSetting.enabled,
      providesAppNotificationSettings: AppleNotificationSetting.notSupported,
    );

void main() {
  setUpAll(() => registerFallbackValue(_FakeRemoteMessage()));

  late _MockMessaging messaging;
  late _MockLocal local;
  late _MockRegistrations registrations;
  late StreamController<RemoteMessage> onMessage;
  late StreamController<RemoteMessage> onOpened;
  late StreamController<String> onRegistered;
  late StreamController<NotificationPayload> localTaps;
  late NotificationService service;

  setUp(() {
    messaging = _MockMessaging();
    local = _MockLocal();
    registrations = _MockRegistrations();
    onMessage = StreamController.broadcast();
    onOpened = StreamController.broadcast();
    onRegistered = StreamController.broadcast();
    localTaps = StreamController.broadcast();

    when(() => local.init()).thenAnswer((_) async {});
    when(() => local.taps).thenAnswer((_) => localTaps.stream);
    when(() => local.launchPayload()).thenAnswer((_) async => null);
    when(() => local.show(any())).thenAnswer((_) async {});
    when(() => local.cancelAll()).thenAnswer((_) async {});

    when(() => messaging.onRegistered).thenAnswer((_) => onRegistered.stream);
    when(() => messaging.getInitialMessage()).thenAnswer((_) async => null);
    when(
      () => messaging.requestPermission(
        alert: any(named: 'alert'),
        badge: any(named: 'badge'),
        sound: any(named: 'sound'),
      ),
    ).thenAnswer((_) async => _settings(AuthorizationStatus.authorized));
    when(() => messaging.register()).thenAnswer((_) async {});
    when(() => messaging.unregister()).thenAnswer((_) async {});

    when(() => registrations.save(any())).thenAnswer((_) async {});
    when(() => registrations.remove()).thenAnswer((_) async {});
    when(() => registrations.current()).thenAnswer((_) async => null);

    service = NotificationService(
      messaging: messaging,
      localNotifications: local,
      registrations: registrations,
      onMessage: onMessage.stream,
      onMessageOpenedApp: onOpened.stream,
    );
  });

  tearDown(() => service.dispose());

  test('init is idempotent: listeners are attached once', () async {
    await Future.wait([service.init(), service.init()]);
    await service.init();

    verify(() => local.init()).called(1);
    verify(() => messaging.getInitialMessage()).called(1);
  });

  test('activate requests permission and registers once', () async {
    await Future.wait([service.activate(), service.activate()]);

    verify(
      () => messaging.requestPermission(alert: true, badge: true, sound: true),
    ).called(1);
    verify(() => messaging.register()).called(1);
    expect(service.isActive, isTrue);
  });

  test('denied permission does not register', () async {
    when(
      () => messaging.requestPermission(
        alert: any(named: 'alert'),
        badge: any(named: 'badge'),
        sound: any(named: 'sound'),
      ),
    ).thenAnswer((_) async => _settings(AuthorizationStatus.denied));

    await service.activate();

    verifyNever(() => messaging.register());
  });

  test('registration failure does not throw', () async {
    when(() => messaging.register()).thenThrow(Exception('no play services'));

    await expectLater(service.activate(), completes);
  });

  test('installation id is saved only while active', () async {
    await service.init();
    onRegistered.add('fid-before-login');
    await pumpEventQueue();
    verifyNever(() => registrations.save(any()));

    await service.activate();
    onRegistered.add('fid-1');
    await pumpEventQueue();
    verify(() => registrations.save('fid-1')).called(1);
  });

  test('foreground messages are shown only while active', () async {
    await service.init();
    final message = RemoteMessage(
      notification: const RemoteNotification(title: 't', body: 'b'),
    );

    onMessage.add(message);
    await pumpEventQueue();
    verifyNever(() => local.show(any()));

    await service.activate();
    onMessage.add(message);
    await pumpEventQueue();
    verify(() => local.show(message)).called(1);
  });

  test('deactivate unregisters, clears tray and stored id', () async {
    await service.activate();
    await service.deactivate();

    verify(() => local.cancelAll()).called(1);
    verify(() => messaging.unregister()).called(1);
    verify(() => registrations.remove()).called(1);
    expect(service.isActive, isFalse);
  });

  test('deactivate when never registered skips unregister', () async {
    await service.init();
    await service.deactivate();

    verifyNever(() => messaging.unregister());
  });

  test('deactivate survives unregister failure', () async {
    when(() => messaging.unregister()).thenThrow(Exception('offline'));
    await service.activate();

    await expectLater(service.deactivate(), completes);
    verify(() => registrations.remove()).called(1);
  });

  test('taps from every source arrive on one stream', () async {
    when(() => messaging.getInitialMessage()).thenAnswer(
      (_) async =>
          RemoteMessage(data: const {'type': 'appointment', 'id': '1'}),
    );
    final taps = <NotificationPayload>[];
    service.taps.listen(taps.add);

    await service.init();
    onOpened.add(RemoteMessage(data: const {'type': 'lab_report'}));
    localTaps.add(const NotificationPayload(type: NotificationType.inventory));
    await pumpEventQueue();

    expect(taps.map((t) => t.type), [
      NotificationType.appointment,
      NotificationType.labReport,
      NotificationType.inventory,
    ]);
    expect(taps.first.id, '1');
  });
}
