import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/core/network/api_exception.dart';
import 'package:frontend/features/doctor/dashboard/data/models/doctor_profile_response.dart';
import 'package:frontend/features/doctor/dashboard/providers/get_all_doctors_repo.dart';

/// Doctors the receptionist can book patients with. Receptionist screens only.
class ReceptionistDoctorsNotifier
    extends AsyncNotifier<List<DoctorProfileResponse>> {
  @override
  Future<List<DoctorProfileResponse>> build() async {
    final repository = ref.watch(getAllDoctorsRepoProvider);

    final response = await repository.getAllDoctors();

    if (!response.success || response.data == null) {
      throw ApiException(message: response.message);
    }

    return response.data!;
  }
}

final receptionistDoctorsProvider =
    AsyncNotifierProvider<
      ReceptionistDoctorsNotifier,
      List<DoctorProfileResponse>
    >(ReceptionistDoctorsNotifier.new);
