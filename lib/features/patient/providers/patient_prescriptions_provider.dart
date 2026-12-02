import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/core/network/api_exception.dart';
import 'package:frontend/features/auth/presentation/providers/auth_provider.dart';
import 'package:frontend/features/prescription/data/models/prescription_response.dart';
import 'package:frontend/features/prescription/data/repo/prescription_repository.dart';
import 'package:frontend/features/prescription/providers/prescription_repo_provider.dart';

/// Prescriptions written for the signed-in patient. Patient screens only.
class PatientPrescriptionsNotifier
    extends AsyncNotifier<List<PrescriptionResponse>> {
  late PrescriptionRepository _repository;

  @override
  Future<List<PrescriptionResponse>> build() async {
    _repository = ref.watch(prescriptionRepoProvider);

    final patientId = ref.watch(authProvider.select((s) => s.user?.id));
    if (patientId == null) return const [];

    final response = await _repository.getPrescriptionsByPatientId(patientId);

    if (!response.success || response.data == null) {
      throw ApiException(message: response.message);
    }

    return response.data!;
  }

  Future<List<int>> downloadPrescriptionPdf(String prescriptionId) {
    return _repository.downloadPrescriptionPdf(prescriptionId);
  }
}

final patientPrescriptionsProvider =
    AsyncNotifierProvider<
      PatientPrescriptionsNotifier,
      List<PrescriptionResponse>
    >(PatientPrescriptionsNotifier.new);
