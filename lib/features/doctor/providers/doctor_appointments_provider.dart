import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/core/network/api_exception.dart';
import 'package:frontend/features/appointment/data/models/appointment_response.dart';
import 'package:frontend/features/appointment/data/models/update_appointment_status_model.dart';
import 'package:frontend/features/appointment/data/repo/appointment_repository.dart';
import 'package:frontend/features/appointment/providers/appointment_repo_provider.dart';
import 'package:frontend/features/auth/presentation/providers/auth_provider.dart';

/// Appointments assigned to the signed-in doctor. Doctor screens only.
class DoctorAppointmentsNotifier
    extends AsyncNotifier<List<AppointmentResponse>> {
  late AppointmentRepository _repository;

  @override
  Future<List<AppointmentResponse>> build() async {
    _repository = ref.watch(appointmentRepoProvider);

    final doctorId = ref.watch(authProvider.select((s) => s.user?.id));
    if (doctorId == null) return const [];

    final response = await _repository.getDoctorAppointments(doctorId);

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

final doctorAppointmentsProvider =
    AsyncNotifierProvider<
      DoctorAppointmentsNotifier,
      List<AppointmentResponse>
    >(DoctorAppointmentsNotifier.new);
