import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/core/network/api_exception.dart';
import 'package:frontend/features/auth/presentation/providers/auth_provider.dart';
import 'package:frontend/features/labReports/data/models/lab_report_response.dart';
import 'package:frontend/features/labReports/data/repos/lab_reports_repository.dart';
import 'package:frontend/features/labReports/providers/lab_reports_repo_provider.dart';

/// Lab reports of the signed-in patient. Patient screens only.
class PatientLabReportsNotifier extends AsyncNotifier<List<LabReportResponse>> {
  late LabReportsRepository _repository;

  @override
  Future<List<LabReportResponse>> build() async {
    _repository = ref.watch(labReportsRepoProvider);

    final patientId = ref.watch(authProvider.select((s) => s.user?.id));
    if (patientId == null) return const [];

    final response = await _repository.getLabReportsByPatientId(patientId);

    if (!response.success || response.data == null) {
      throw ApiException(message: response.message);
    }

    return response.data!;
  }

  Future<String> getDownloadUrl(String reportId) async {
    final response = await _repository.getDownloadUrl(reportId);

    if (!response.success || response.data == null) {
      throw ApiException(message: response.message);
    }

    return response.data!;
  }
}

final patientLabReportsProvider =
    AsyncNotifierProvider<PatientLabReportsNotifier, List<LabReportResponse>>(
      PatientLabReportsNotifier.new,
    );
