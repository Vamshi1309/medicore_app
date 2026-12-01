import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:frontend/core/network/api_constants.dart';
import 'package:frontend/core/services/notifications/notification_logger.dart';
import 'package:frontend/core/storage/token_manager.dart';

/// Stores this device's FCM registration (Firebase Installation ID).
///
/// The backend integration lives here (send the id on [save], delete it on
/// [remove]) without changing `NotificationService`.
abstract interface class DeviceRegistrationRepository {
  Future<void> save(String installationId);

  Future<void> remove();

  Future<String?> current();
}

class SecureDeviceRegistrationRepository
    implements DeviceRegistrationRepository {
  SecureDeviceRegistrationRepository(this._dio, [FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final Dio _dio;
  final FlutterSecureStorage _storage;

  static const _installationIdKey = 'fcm_installation_id';

  @override
  Future<void> save(String installationId) async {
    if (await current() == installationId) return;

    // Register with the backend first and only then remember the id locally,
    // so a failed request is retried on the next registration callback.
    await _dio.post<void>(
      ApiConstants.devices,
      data: {'installationId': installationId, 'platform': _platform},
    );
    await _storage.write(key: _installationIdKey, value: installationId);
  }

  @override
  Future<void> remove() async {
    final installationId = await current();
    // On logout this runs before the access token is cleared. On session
    // expiry there is no token left; the backend then drops the id once FCM
    // reports it as unregistered (or reassigns it on the next login).
    if (installationId != null && await TokenManager.getAccessToken() != null) {
      try {
        await _dio.delete<void>(ApiConstants.device(installationId));
      } catch (e) {
        notificationLog('Backend unregister failed', e);
      }
    }
    await _storage.delete(key: _installationIdKey);
  }

  @override
  Future<String?> current() => _storage.read(key: _installationIdKey);

  static String get _platform =>
      kIsWeb ? 'WEB' : defaultTargetPlatform.name.toUpperCase();
}
