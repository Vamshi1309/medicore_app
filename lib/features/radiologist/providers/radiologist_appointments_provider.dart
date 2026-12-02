import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/core/network/api_exception.dart';
import 'package:frontend/features/appointment/data/models/appointment_response.dart';
import 'package:frontend/features/appointment/providers/appointment_repo_provider.dart';
import 'package:frontend/features/auth/presentation/providers/auth_provider.dart';

/// Appointments the radiologist can attach a report to (read-only).
/// Radiologist screens only.
final radiologistAppointmentsProvider =
    FutureProvider.autoDispose<List<AppointmentResponse>>((ref) async {
      final userId = ref.watch(authProvider.select((s) => s.user?.id));
      if (userId == null) return const [];

      final repository = ref.watch(appointmentRepoProvider);

      final response = await repository.getAllAppointments();

      if (!response.success || response.data == null) {
        throw ApiException(message: response.message);
      }

      return response.data!;
    });
