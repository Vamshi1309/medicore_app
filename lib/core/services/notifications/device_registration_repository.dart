import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Stores this device's FCM registration (Firebase Installation ID).
///
/// The backend integration plugs in here later (send the id on [save],
/// delete it on [remove]) without changing `NotificationService`.
abstract interface class DeviceRegistrationRepository {
  Future<void> save(String installationId);

  Future<void> remove();

  Future<String?> current();
}

class SecureDeviceRegistrationRepository
    implements DeviceRegistrationRepository {
  SecureDeviceRegistrationRepository([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _installationIdKey = 'fcm_installation_id';

  @override
  Future<void> save(String installationId) async {
    if (await current() == installationId) return;
    await _storage.write(key: _installationIdKey, value: installationId);
    // TODO(backend): register `installationId` for the logged-in user once
    // the backend exposes a device-registration endpoint.
  }

  @override
  Future<void> remove() async {
    // TODO(backend): unregister this device for the logged-in user
    // (must run before the access token is cleared).
    await _storage.delete(key: _installationIdKey);
  }

  @override
  Future<String?> current() => _storage.read(key: _installationIdKey);
}
