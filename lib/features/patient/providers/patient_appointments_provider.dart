import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/core/network/api_exception.dart';
import 'package:frontend/features/appointment/data/models/appointment_response.dart';
import 'package:frontend/features/appointment/data/repo/appointment_repository.dart';
import 'package:frontend/features/appointment/providers/appointment_repo_provider.dart';
import 'package:frontend/features/auth/presentation/providers/auth_provider.dart';
import 'package:frontend/features/patient/dashboard/presentation/state/appointment_state.dart';

/// Appointments of the signed-in patient. Patient screens only.
class PatientAppointmentsNotifier
    extends AsyncNotifier<List<AppointmentResponse>> {
  late AppointmentRepository _repository;

  bool isCreatingAppointment = false;

  @override
  Future<List<AppointmentResponse>> build() async {
    _repository = ref.watch(appointmentRepoProvider);

    final patientId = ref.watch(authProvider.select((s) => s.user?.id));
    if (patientId == null) return const [];

    final response = await _repository.getPatientAppointments(patientId);

    if (!response.success || response.data == null) {
      throw ApiException(message: response.message);
    }

    return response.data!;
  }

  Future<AppointmentResponse> createAppointment(
    AppointmentBookingState booking,
  ) async {
    final patientId = ref.read(authProvider).user?.id;
    if (patientId == null) {
      throw ApiException(message: 'You are not signed in');
    }

    try {
      isCreatingAppointment = true;

      final response = await _repository.createAppointment(booking, patientId);

      if (!response.success || response.data == null) {
        throw ApiException(message: response.message);
      }

      final newAppointment = response.data!;

      state = AsyncData([...state.value ?? [], newAppointment]);

      return newAppointment;
    } finally {
      isCreatingAppointment = false;
    }
  }
}

final patientAppointmentsProvider =
    AsyncNotifierProvider<
      PatientAppointmentsNotifier,
      List<AppointmentResponse>
    >(PatientAppointmentsNotifier.new);
