import 'package:frontend/core/router/app_routes.dart';
import 'package:frontend/core/services/notifications/notification_payload.dart';
import 'package:frontend/shared/enums/user_role.dart';

/// Screen to open when [role] taps a notification described by [payload].
///
/// Returns null when there is nowhere sensible to go (e.g. admin, which has
/// no screens yet); the app then stays where it is.
String? notificationRoute(NotificationPayload payload, UserRole role) {
  final type = payload.type;
  switch (role) {
    case UserRole.patient:
      return switch (type) {
        NotificationType.appointment => AppRoutes.patientAppointment,
        NotificationType.labReport ||
        NotificationType.radiologyReport ||
        NotificationType.prescription => AppRoutes.patientRecord,
        _ => AppRoutes.patientHome,
      };
    case UserRole.doctor:
      return switch (type) {
        NotificationType.appointment => AppRoutes.doctorAppointments,
        NotificationType.prescription => AppRoutes.doctorPrescriptions,
        _ => AppRoutes.doctorHome,
      };
    case UserRole.receptionist:
      return switch (type) {
        NotificationType.appointment => AppRoutes.receptionistAppointments,
        _ => AppRoutes.receptionistHome,
      };
    case UserRole.pharmacist:
      return switch (type) {
        NotificationType.prescription => AppRoutes.pharmacistPrescriptions,
        NotificationType.inventory => AppRoutes.pharmacistInventory,
        _ => AppRoutes.pharmacistHome,
      };
    case UserRole.radiologist:
      return switch (type) {
        NotificationType.radiologyReport => AppRoutes.radiologistReports,
        _ => AppRoutes.radiologistHome,
      };
    case UserRole.admin:
      return null;
  }
}
