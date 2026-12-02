import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/core/network/api_exception.dart';
import 'package:frontend/features/appointment/data/models/appointment_response.dart';
import 'package:frontend/features/appointment/data/models/update_appointment_status_model.dart';
import 'package:frontend/features/appointment/data/repo/appointment_repository.dart';
import 'package:frontend/features/appointment/providers/appointment_repo_provider.dart';
import 'package:frontend/features/auth/presentation/providers/auth_provider.dart';

/// Every appointment in the hospital, as managed at the front desk.
/// Receptionist screens only.
class ReceptionistAppointmentsNotifier
    extends AsyncNotifier<List<AppointmentResponse>> {
  late AppointmentRepository _repository;

  @override
  Future<List<AppointmentResponse>> build() async {
    _repository = ref.watch(appointmentRepoProvider);

    final userId = ref.watch(authProvider.select((s) => s.user?.id));
    if (userId == null) return const [];

    final response = await _repository.getAllAppointments();

    if (!response.success || response.data == null) {
      throw ApiException(message: response.message);
    }

    return response.data!;
  }

  Future<AppointmentResponse> updateAppointmentStatus(
    UpdateAppointmentStatusRequest req,
    String appointmentId,
  ) async {
    try {
      final response = await _repository.updateAppointmentStatus(
        req,
        appointmentId,
      );

      if (!response.success || response.data == null) {
        throw ApiException(message: response.message);
      }

      final updatedAppointment = response.data!;

      state = AsyncData(
        (state.value ?? []).map((appointment) {
          return appointment.appointmentId == appointmentId
              ? updatedAppointment
              : appointment;
        }).toList(),
      );

      return updatedAppointment;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }
}

final receptionistAppointmentsProvider =
    AsyncNotifierProvider<
      ReceptionistAppointmentsNotifier,
      List<AppointmentResponse>
    >(ReceptionistAppointmentsNotifier.new);
