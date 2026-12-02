import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/core/network/api_exception.dart';
import 'package:frontend/features/inventory/data/models/medicine_response.dart';
import 'package:frontend/features/inventory/providers/inventory_repo_provider.dart';

/// Medicines the doctor can pick from when writing a prescription.
/// Read-only and separate from the pharmacist's inventory state.
final doctorMedicinesProvider = FutureProvider<List<MedicineResponse>>((
  ref,
) async {
  final repository = ref.watch(inventoryRepoProvider);

  final response = await repository.getAllMedicines();

  if (response.data == null) {
    throw ApiException(message: response.message);
  }

  return response.data!;
});
