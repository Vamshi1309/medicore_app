import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/core/network/api_exception.dart';
import 'package:frontend/core/network/api_response.dart';
import 'package:frontend/features/inventory/data/models/add_medicine_request.dart';
import 'package:frontend/features/inventory/data/models/medicine_response.dart';
import 'package:frontend/features/inventory/data/repo/inventory_repo.dart';
import 'package:frontend/features/inventory/providers/inventory_repo_provider.dart';

const _lowStockThreshold = 10;

List<MedicineResponse> _unwrap(ApiResponse<List<MedicineResponse>> response) {
  if (response.data == null) {
    throw ApiException(message: response.message);
  }
  return response.data!;
}

// ============================================================
// ALL MEDICINES
// ============================================================

class PharmacistInventoryNotifier
    extends AsyncNotifier<List<MedicineResponse>> {
  late InventoryRepository _repository;

  @override
  Future<List<MedicineResponse>> build() async {
    _repository = ref.watch(inventoryRepoProvider);

    final response = await _repository.getAllMedicines();
    return _unwrap(response);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final response = await _repository.getAllMedicines();
      return _unwrap(response);
    });
  }
}

final pharmacistInventoryProvider =
    AsyncNotifierProvider<PharmacistInventoryNotifier, List<MedicineResponse>>(
      PharmacistInventoryNotifier.new,
    );

// ============================================================
// LOW STOCK
// ============================================================

class PharmacistLowStockNotifier extends AsyncNotifier<List<MedicineResponse>> {
  late InventoryRepository _repository;

  @override
  Future<List<MedicineResponse>> build() async {
    _repository = ref.watch(inventoryRepoProvider);

    final response = await _repository.getLowStockMedicines(_lowStockThreshold);
    return _unwrap(response);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final response = await _repository.getLowStockMedicines(
        _lowStockThreshold,
      );
      return _unwrap(response);
    });
  }
}

final pharmacistLowStockProvider =
    AsyncNotifierProvider<PharmacistLowStockNotifier, List<MedicineResponse>>(
      PharmacistLowStockNotifier.new,
    );

// ============================================================
// EXPIRED
// ============================================================

class PharmacistExpiredMedicinesNotifier
    extends AsyncNotifier<List<MedicineResponse>> {
  late InventoryRepository _repository;

  @override
  Future<List<MedicineResponse>> build() async {
    _repository = ref.watch(inventoryRepoProvider);

    final response = await _repository.getExpiredMedicines();
    return _unwrap(response);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final response = await _repository.getExpiredMedicines();
      return _unwrap(response);
    });
  }
}

final pharmacistExpiredMedicinesProvider =
    AsyncNotifierProvider<
      PharmacistExpiredMedicinesNotifier,
      List<MedicineResponse>
    >(PharmacistExpiredMedicinesNotifier.new);

// ============================================================
// ADD MEDICINE
// ============================================================

class PharmacistAddMedicineNotifier extends AsyncNotifier<MedicineResponse?> {
  late InventoryRepository _repository;

  @override
  Future<MedicineResponse?> build() async {
    _repository = ref.watch(inventoryRepoProvider);
    return null;
  }

  Future<MedicineResponse> addMedicine(AddMedicineRequest request) async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final response = await _repository.addMedicine(request);

      if (response.data == null) {
        throw ApiException(message: response.message);
      }

      return response.data!;
    });

    final medicine = state.value;
    if (medicine == null) {
      final error = state.error;
      throw error is ApiException
          ? error
          : ApiException(message: 'Unable to add medicine');
    }

    return medicine;
  }
}

final pharmacistAddMedicineProvider =
    AsyncNotifierProvider<PharmacistAddMedicineNotifier, MedicineResponse?>(
      PharmacistAddMedicineNotifier.new,
    );
