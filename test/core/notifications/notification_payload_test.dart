import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/router/app_routes.dart';
import 'package:frontend/core/services/notifications/notification_payload.dart';
import 'package:frontend/core/services/notifications/notification_routes.dart';
import 'package:frontend/shared/enums/user_role.dart';

void main() {
  group('NotificationPayload', () {
    test('parses type and id from FCM data', () {
      final payload = NotificationPayload.fromData({
        'type': 'lab_report',
        'id': 42,
      });
      expect(payload.type, NotificationType.labReport);
      expect(payload.id, '42');
    });

    test('unknown or missing type falls back to general', () {
      expect(
        NotificationPayload.fromData({'type': 'something_new'}).type,
        NotificationType.general,
      );
      expect(NotificationPayload.fromData({}).type, NotificationType.general);
    });

    test('blank id becomes null', () {
      expect(NotificationPayload.fromData({'id': '  '}).id, isNull);
    });

    test('encode / tryDecode round-trips', () {
      const payload = NotificationPayload(
        type: NotificationType.appointment,
        id: '7',
      );
      expect(NotificationPayload.tryDecode(payload.encode()), payload);
    });

    test('tryDecode returns null for malformed input', () {
      expect(NotificationPayload.tryDecode(null), isNull);
      expect(NotificationPayload.tryDecode(''), isNull);
      expect(NotificationPayload.tryDecode('not json'), isNull);
      expect(NotificationPayload.tryDecode('[1,2]'), isNull);
    });
  });

  group('notificationRoute', () {
    NotificationPayload of(NotificationType t) => NotificationPayload(type: t);

    test('patient', () {
      expect(
        notificationRoute(of(NotificationType.appointment), UserRole.patient),
        AppRoutes.patientAppointment,
      );
      expect(
        notificationRoute(of(NotificationType.labReport), UserRole.patient),
        AppRoutes.patientRecord,
      );
      expect(
        notificationRoute(of(NotificationType.general), UserRole.patient),
        AppRoutes.patientHome,
      );
    });

    test('staff roles', () {
      expect(
        notificationRoute(of(NotificationType.appointment), UserRole.doctor),
        AppRoutes.doctorAppointments,
      );
      expect(
        notificationRoute(
          of(NotificationType.prescription),
          UserRole.pharmacist,
        ),
        AppRoutes.pharmacistPrescriptions,
      );
      expect(
        notificationRoute(
          of(NotificationType.radiologyReport),
          UserRole.radiologist,
        ),
        AppRoutes.radiologistReports,
      );
      expect(
        notificationRoute(
          of(NotificationType.appointment),
          UserRole.receptionist,
        ),
        AppRoutes.receptionistAppointments,
      );
    });

    test('a type that does not apply to the role goes home', () {
      expect(
        notificationRoute(of(NotificationType.inventory), UserRole.doctor),
        AppRoutes.doctorHome,
      );
    });

    test('admin has no destination', () {
      expect(
        notificationRoute(of(NotificationType.appointment), UserRole.admin),
        isNull,
      );
    });
  });
}
