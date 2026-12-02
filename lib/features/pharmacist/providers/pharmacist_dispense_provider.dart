import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/core/network/api_exception.dart';
import 'package:frontend/features/auth/presentation/providers/auth_provider.dart';
import 'package:frontend/features/pharmacy/data/models/dispense_medicine_request.dart';
import 'package:frontend/features/pharmacy/data/models/dispense_response.dart';
import 'package:frontend/features/pharmacy/data/repos/pharmacy_repository.dart';
import 'package:frontend/features/pharmacy/providers/pharmacy_repo_provider.dart';

/// Dispense action state (loading / result). Pharmacist screens only.
class PharmacistDispenseNotifier extends AsyncNotifier<DispenseResponse?> {
  late PharmacyRepository _repository;

  @override
  Future<DispenseResponse?> build() async {
    _repository = ref.watch(pharmacyRepoProvider);
    return null;
  }

  Future<DispenseResponse> dispenseMedicine(
    DispenseMedicineRequest request,
  ) async {
    state = const AsyncLoading();

    try {
      final response = await _repository.dispenseMedicine(request);

      if (!response.success || response.data == null) {
        throw ApiException(message: response.message);
      }

      state = AsyncData(response.data!);
      return response.data!;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }
}

final pharmacistDispenseProvider =
    AsyncNotifierProvider<PharmacistDispenseNotifier, DispenseResponse?>(
      PharmacistDispenseNotifier.new,
    );

/// Dispenses done by the signed-in pharmacist.
final pharmacistDispenseHistoryProvider =
    FutureProvider.autoDispose<List<DispenseResponse>>((ref) async {
      final pharmacistId = ref.watch(authProvider.select((s) => s.user?.id));
      if (pharmacistId == null) return const [];

      final repository = ref.watch(pharmacyRepoProvider);

      final response = await repository.getDispenseHistoryByPharmacistId(
        pharmacistId,
      );

      if (!response.success) {
        throw ApiException(message: response.message);
      }

      return response.data ?? const [];
    });
