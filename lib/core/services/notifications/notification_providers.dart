import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/core/providers/network_providers.dart';
import 'package:frontend/core/services/notifications/device_registration_repository.dart';
import 'package:frontend/core/services/notifications/local_notification_service.dart';
import 'package:frontend/core/services/notifications/notification_service.dart';

final firebaseMessagingProvider = Provider<FirebaseMessaging>(
  (ref) => FirebaseMessaging.instance,
);

final localNotificationServiceProvider = Provider<LocalNotificationService>((
  ref,
) {
  final service = LocalNotificationService();
  ref.onDispose(service.dispose);
  return service;
});

final deviceRegistrationRepositoryProvider =
    Provider<DeviceRegistrationRepository>(
      (ref) => SecureDeviceRegistrationRepository(ref.watch(dioProvider)),
    );

final notificationServiceProvider = Provider<NotificationService>((ref) {
  final service = NotificationService(
    messaging: ref.watch(firebaseMessagingProvider),
    localNotifications: ref.watch(localNotificationServiceProvider),
    registrations: ref.watch(deviceRegistrationRepositoryProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});
