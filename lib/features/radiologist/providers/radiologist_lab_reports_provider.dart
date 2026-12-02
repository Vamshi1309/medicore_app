import 'dart:async';

import 'package:frontend/core/network/api_exception.dart';
import 'package:frontend/features/labReports/data/models/create_lab_report_request.dart';
import 'package:frontend/features/labReports/data/models/lab_report_response.dart';
import 'package:frontend/features/labReports/providers/lab_reports_repo_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'radiologist_lab_reports_provider.g.dart';

/// Reports uploaded by the signed-in radiologist. Radiologist screens only.
@riverpod
Future<List<LabReportResponse>> radiologistLabReports(Ref ref) async {
  final repository = ref.watch(labReportsRepoProvider);

  final response = await repository.getMyLabReports();

  if (response.data == null) {
    throw ApiException(message: response.message);
  }

  return response.data!;
}

/// Upload action state for a new lab report. Radiologist screens only.
@riverpod
class RadiologistCreateLabReport extends _$RadiologistCreateLabReport {
  @override
  FutureOr<LabReportResponse?> build() {
    return null;
  }

  Future<LabReportResponse> createLabReport(
    CreateLabReportRequest request,
  ) async {
    if (ref.mounted) state = const AsyncLoading();

    try {
      final repository = ref.read(labReportsRepoProvider);

      final response = await repository.createLabReport(request);

      if (response.data == null) {
        throw ApiException(
          message: response.message.isEmpty
              ? 'Could not upload the report'
              : response.message,
        );
      }

      if (ref.mounted) state = AsyncData(response.data!);

      return response.data!;
    } catch (e, stackTrace) {
      if (ref.mounted) state = AsyncError(e, stackTrace);
      rethrow;
    }
  }
}
