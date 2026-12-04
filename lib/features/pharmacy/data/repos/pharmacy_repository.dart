import 'package:dio/dio.dart';
import 'package:frontend/core/network/api_client.dart';
import 'package:frontend/core/network/api_constants.dart';
import 'package:frontend/core/network/api_exception.dart';
import 'package:frontend/core/network/api_response.dart';
import 'package:frontend/features/pharmacy/data/models/dispense_medicine_request.dart';
import 'package:frontend/features/pharmacy/data/models/dispense_response.dart';

class PharmacyRepository {
  final ApiClient apiClient;

  const PharmacyRepository({required this.apiClient});

  /// "No history yet" is an empty list, not an error. Older backends answer
  /// that case with 404 "No dispense history found ...", so map it to [].
  static ApiResponse<List<DispenseResponse>> _emptyHistory() =>
      const ApiResponse(success: true, message: 'No dispense history', data: []);

  static bool _isNotFound(DioException e) => e.response?.statusCode == 404;

  Future<ApiResponse<List<DispenseResponse>>> getDispenseHistoryByPatientId(
    String patientId,
  ) async {
    try {
      final response = await apiClient.get(
        ApiConstants.getDispenseHistoryByPatientId(patientId),
      );

      return ApiResponse.fromJson(
        response.data,
        (data) => (data as List)
            .map((e) => DispenseResponse.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (e) {
      if (_isNotFound(e)) return _emptyHistory();

      // If backend returned an ApiResponse with a message
      if (e.response?.data != null) {
        final data = e.response!.data;

        throw ApiException(message: data['message'] ?? "Something went wrong");
      }

      // Already converted elsewhere
      if (e.error is ApiException) {
        throw e.error as ApiException;
      }

      throw ApiException(message: "Something went wrong");
    }
  }

  Future<ApiResponse<List<DispenseResponse>>> getDispenseHistoryByPharmacistId(
    String pharmacistId,
  ) async {
    try {
      final response = await apiClient.get(
        ApiConstants.getDispenseHistoryByPharmacistId(pharmacistId),
      );

      return ApiResponse.fromJson(
        response.data,
        (data) => (data as List)
            .map((e) => DispenseResponse.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (e) {
      if (_isNotFound(e)) return _emptyHistory();

      if (e.response?.data != null) {
        final data = e.response!.data;

        throw ApiException(message: data['message'] ?? "Something went wrong");
      }

      if (e.error is ApiException) {
        throw e.error as ApiException;
      }

      throw ApiException(message: "Something went wrong");
    }
  }

  Future<ApiResponse<DispenseResponse>> dispenseMedicine(
    DispenseMedicineRequest request,
  ) async {
    try {
      final response = await apiClient.post(
        ApiConstants.dispenseMedicine,
        data: request.toJson(),
      );

      return ApiResponse.fromJson(
        response.data,
        (data) => DispenseResponse.fromJson(data as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      if (e.response?.data != null) {
        final data = e.response!.data;

        throw ApiException(message: data['message'] ?? 'Something went wrong');
      }

      if (e.error is ApiException) {
        throw e.error as ApiException;
      }

      throw ApiException(message: 'Something went wrong');
    }
  }
}
