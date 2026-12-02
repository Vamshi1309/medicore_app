import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/core/network/api_exception.dart';
import 'package:frontend/features/auth/presentation/providers/auth_provider.dart';
import 'package:frontend/features/prescription/data/models/prescription_response.dart';
import 'package:frontend/features/prescription/providers/prescription_repo_provider.dart';

/// All prescriptions waiting at / handled by the pharmacy.
/// Pharmacist screens only.
final pharmacistPrescriptionsProvider =
    FutureProvider.autoDispose<List<PrescriptionResponse>>((ref) async {
      final userId = ref.watch(authProvider.select((s) => s.user?.id));
      if (userId == null) return const [];

      final repository = ref.watch(prescriptionRepoProvider);
      final response = await repository.getAllPrescriptions();

      if (!response.success) {
        throw ApiException(message: response.message);
      }

      return response.data ?? const [];
    });

/// A single prescription opened on the dispense screen.
final pharmacistPrescriptionByIdProvider = FutureProvider.autoDispose
    .family<PrescriptionResponse, String>((ref, prescriptionId) async {
      final repository = ref.watch(prescriptionRepoProvider);

      final response = await repository.getPrescriptionByPrescriptionId(
        prescriptionId,
      );

      if (!response.success || response.data == null) {
        throw ApiException(message: response.message);
      }

      return response.data!;
    });
