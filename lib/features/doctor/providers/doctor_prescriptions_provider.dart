import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/core/network/api_exception.dart';
import 'package:frontend/features/auth/presentation/providers/auth_provider.dart';
import 'package:frontend/features/prescription/data/models/create_prescription_request.dart';
import 'package:frontend/features/prescription/data/models/prescription_response.dart';
import 'package:frontend/features/prescription/data/models/update_prescription_request.dart';
import 'package:frontend/features/prescription/data/repo/prescription_repository.dart';
import 'package:frontend/features/prescription/providers/prescription_repo_provider.dart';

/// Prescriptions written by the signed-in doctor. Doctor screens only.
class DoctorPrescriptionsNotifier
    extends AsyncNotifier<List<PrescriptionResponse>> {
  late PrescriptionRepository _repository;

  @override
  Future<List<PrescriptionResponse>> build() async {
    _repository = ref.watch(prescriptionRepoProvider);

    final doctorId = ref.watch(authProvider.select((s) => s.user?.id));
    if (doctorId == null) return const [];

    final response = await _repository.getPrescriptionsByDoctorId(doctorId);

    if (!response.success || response.data == null) {
      throw ApiException(message: response.message);
    }

    return response.data!;
  }

  Future<PrescriptionResponse> getPrescriptionByAppointmentId(
    String appointmentId,
  ) async {
    final response = await _repository.getPrescriptionByAppointmentId(
      appointmentId,
    );

    if (!response.success || response.data == null) {
      throw ApiException(message: response.message);
    }

    return response.data!;
  }

  Future<List<int>> downloadPrescriptionPdf(String prescriptionId) {
    return _repository.downloadPrescriptionPdf(prescriptionId);
  }

  Future<PrescriptionResponse> createPrescription(
    CreatePrescriptionRequest req,
  ) async {
    final response = await _repository.createPrescription(req);

    if (!response.success || response.data == null) {
      throw ApiException(message: response.message);
    }

    final created = response.data!;

    final current = state.value;
    if (current != null) {
      state = AsyncData([...current, created]);
    }

    return created;
  }

  Future<PrescriptionResponse> updatePrescription(
    UpdatePrescriptionRequest req,
    String prescriptionId,
  ) async {
    final response = await _repository.updatePrescription(req, prescriptionId);

    if (!response.success || response.data == null) {
      throw ApiException(message: response.message);
    }

    final updated = response.data!;

    final current = state.value;
    if (current != null) {
      state = AsyncData(
        current.map((prescription) {
          return prescription.prescriptionId == prescriptionId
              ? updated
              : prescription;
        }).toList(),
      );
    }

    return updated;
  }
}

final doctorPrescriptionsProvider =
    AsyncNotifierProvider<
      DoctorPrescriptionsNotifier,
      List<PrescriptionResponse>
    >(DoctorPrescriptionsNotifier.new);
