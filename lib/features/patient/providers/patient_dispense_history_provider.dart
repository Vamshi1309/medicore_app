import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/core/network/api_exception.dart';
import 'package:frontend/features/auth/presentation/providers/auth_provider.dart';
import 'package:frontend/features/pharmacy/data/models/dispense_response.dart';
import 'package:frontend/features/pharmacy/providers/pharmacy_repo_provider.dart';

/// Medicines dispensed to the signed-in patient. Patient screens only.
class PatientDispenseHistoryNotifier
    extends AsyncNotifier<List<DispenseResponse>> {
  @override
  Future<List<DispenseResponse>> build() async {
    final repository = ref.watch(pharmacyRepoProvider);

    final patientId = ref.watch(authProvider.select((s) => s.user?.id));
    if (patientId == null) return const [];

    final response = await repository.getDispenseHistoryByPatientId(patientId);

    if (!response.success || response.data == null) {
      throw ApiException(message: response.message);
    }

    return response.data!;
  }
}

final patientDispenseHistoryProvider =
    AsyncNotifierProvider<
      PatientDispenseHistoryNotifier,
      List<DispenseResponse>
    >(PatientDispenseHistoryNotifier.new);
