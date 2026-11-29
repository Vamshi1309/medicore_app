import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:frontend/core/network/api_client.dart';
import 'package:frontend/core/network/api_constants.dart';
import 'package:frontend/core/network/api_exception.dart';
import 'package:frontend/core/network/api_response.dart';
import 'package:frontend/features/doctor/dashboard/data/models/doctor_profile_response.dart';
import 'package:frontend/features/doctor/profile/data/models/update_doctor_profile_req.dart';

class DoctorProfileRepo {
  final ApiClient apiClient;

  const DoctorProfileRepo({required this.apiClient});

  Future<ApiResponse<DoctorProfileResponse>> getMyProfile() async {
    try {
      debugPrint('========== GET DOCTOR PROFILE REPOSITORY ==========');
      debugPrint('[GET PROFILE] Endpoint: ${ApiConstants.doctorProfile}');
      debugPrint('[GET PROFILE] Sending GET request...');

      final response = await apiClient.get(ApiConstants.doctorProfile);

      debugPrint('[GET PROFILE] HTTP Status: ${response.statusCode}');
      debugPrint('[GET PROFILE] Raw Response: ${response.data}');

      final parsedResponse = ApiResponse.fromJson(
        response.data,
        (data) => DoctorProfileResponse.fromJson(data as Map<String, dynamic>),
      );

      debugPrint('[GET PROFILE] Parsed Success: ${parsedResponse.success}');
      debugPrint('[GET PROFILE] Parsed Message: ${parsedResponse.message}');
      debugPrint('[GET PROFILE] Parsed Data: ${parsedResponse.data}');

      if (parsedResponse.data != null) {
        final profile = parsedResponse.data!;

        debugPrint('---------- PARSED PROFILE ----------');
        debugPrint('Name: ${profile.name}');
        debugPrint('Email: ${profile.email}');
        debugPrint('Phone: ${profile.phoneNumber}');
        debugPrint('Specialization: ${profile.specialization}');
        debugPrint('Qualification: ${profile.qualification}');
        debugPrint('Experience: ${profile.experienceInYears}');
        debugPrint('-----------------------------------');
      }

      return parsedResponse;
    } on DioException catch (e) {
      debugPrint('[GET PROFILE] DIO ERROR');
      debugPrint('[GET PROFILE] Error: ${e.message}');
      debugPrint('[GET PROFILE] Status: ${e.response?.statusCode}');
      debugPrint('[GET PROFILE] Error Response: ${e.response?.data}');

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

  Future<ApiResponse<DoctorProfileResponse>> updateMyProfile(
    UpdateDoctorProfileReq req,
  ) async {
    try {
      final response = await apiClient.put(
        ApiConstants.doctorProfile,
        data: req.toJson(),
      );

      return ApiResponse.fromJson(
        response.data,
        (data) => DoctorProfileResponse.fromJson(data as Map<String, dynamic>),
      );
    } on DioException catch (e) {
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
}
