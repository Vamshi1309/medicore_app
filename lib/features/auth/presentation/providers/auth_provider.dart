import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/core/network/api_exception.dart';
import 'package:frontend/core/network/dio_client.dart';
import 'package:frontend/core/services/notifications/notification_providers.dart';
import 'package:frontend/core/storage/token_manager.dart';
import 'package:frontend/features/auth/data/models/request/patient_login_request.dart';
import 'package:frontend/features/auth/data/models/request/send_otp_request.dart';
import 'package:frontend/features/auth/data/models/request/staff_login_request.dart';
import 'package:frontend/features/auth/data/models/request/verify_login_otp.dart';
import 'package:frontend/features/auth/data/models/request/verify_register_otp.dart';
import 'package:frontend/features/auth/data/repositories/auth_respository.dart';
import 'package:frontend/features/auth/presentation/providers/auth_state.dart';
import 'package:frontend/features/auth/providers/auth_repository_provider.dart';

class AuthNotifier extends Notifier<AuthState> {
  late AuthRepository repository;

  @override
  AuthState build() {
    repository = ref.read(authRepositoryProvider);

    DioClient.onSessionExpired = _handleSessionExpired;
    ref.onDispose(() => DioClient.onSessionExpired = null);

    return const AuthState();
  }

  void _handleSessionExpired() {
    state = const AuthState(isInitialized: true);
  }

  Future<void> patientLogin(PatientLoginRequest req) async {
    try {
      state = state.copyWith(isLoading: true, error: null, message: null);

      final response = await repository.patientLogin(req);

      if (!response.success || response.data == null) {
        state = state.copyWith(isLoading: false, error: response.message);
        return;
      }

      await TokenManager.saveTokens(
        accessToken: response.data!.accessToken,
        refreshToken: response.data!.refreshToken,
      );

      await getMe();

      state = state.copyWith(
        isLoading: false,
        isInitialized: true,
        message: response.message,
      );
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Something went wrong');
    }
  }

  Future<void> staffLogin(StaffLoginRequest req) async {
    try {
      state = state.copyWith(isLoading: true, error: null, message: null);

      final response = await repository.staffLogin(req);

      if (!response.success || response.data == null) {
        state = state.copyWith(isLoading: false, error: response.message);
        return;
      }

      await TokenManager.saveTokens(
        accessToken: response.data!.accessToken,
        refreshToken: response.data!.refreshToken,
      );

      await getMe();

      state = state.copyWith(
        isLoading: false,
        isInitialized: true,
        message: response.message,
      );
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Something went wrong');
    }
  }

  Future<void> logout() async {
    // Before clearing tokens: unregistering the device will need auth.
    await ref.read(notificationServiceProvider).deactivate();
    try {
      await repository.logout();
    } catch (_) {}
    await TokenManager.clearTokens();
    state = const AuthState(
      isInitialized: true,
      message: 'Logged out successfully',
    );
  }

  Future<void> checkAuthentication() async {
    try {
      final refresh = await TokenManager.getRefreshToken();
      if (refresh == null) {
        state = const AuthState(isInitialized: true);
        return;
      }
      await getMe().timeout(const Duration(seconds: 20));
    } catch (_) {
      // Refresh rejected: the interceptor already reset the state.
      // Network/server error: tokens are kept.
    } finally {
      state = state.copyWith(isInitialized: true);
    }
  }

  Future<bool> sendRegisterOtpRequest(String phoneNumber) async {
    try {
      state = state.copyWith(isLoading: true, error: null, message: null);

      final response = await repository.sendRegistrationOtp(
        SendOtpRequest(phoneNumber: phoneNumber),
      );

      if (!response.success || response.data == null) {
        state = state.copyWith(isLoading: false, error: response.message);
        return false;
      }

      state = state.copyWith(isLoading: false, message: response.message);

      return true;
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);

      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Something went wrong');

      return false;
    }
  }

  Future<bool> verifyRegistrationOtp(
    VerifyRegistrationOtpRequest request,
  ) async {
    state = state.copyWith(isLoading: true, error: null, message: null);

    try {
      final response = await repository.verifyRegistrationOtp(request);

      if (!response.success || response.data == null) {
        state = state.copyWith(isLoading: false, error: response.message);
        return false;
      }

      state = state.copyWith(isLoading: false, message: response.message);

      return true;
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);

      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Something went wrong');

      return false;
    }
  }

  Future<bool> sendLoginOtp(String phoneNumber) async {
    state = state.copyWith(isLoading: true, error: null, message: null);

    try {
      final response = await repository.sendLoginOtp(
        SendOtpRequest(phoneNumber: phoneNumber),
      );

      if (!response.success || response.data == null) {
        state = state.copyWith(isLoading: false, error: response.message);
        return false;
      }

      state = state.copyWith(isLoading: false, message: response.message);

      return true;
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);

      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Something went wrong');

      return false;
    }
  }

  Future<bool> verifyLoginOtp(VerifyLoginOtpRequest request) async {
    state = state.copyWith(isLoading: true, error: null, message: null);

    try {
      final response = await repository.verifyLoginOtp(request);

      if (!response.success || response.data == null) {
        state = state.copyWith(isLoading: false, error: response.message);
        return false;
      }

      final loginData = response.data!;

      await TokenManager.saveTokens(
        accessToken: loginData.accessToken,
        refreshToken: loginData.refreshToken,
      );

      await getMe();

      state = state.copyWith(
        isLoading: false,
        isInitialized: true,
        message: response.message,
      );

      return true;
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);

      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Something went wrong');

      return false;
    }
  }

  void updateUserProfile({required String name, required String phoneNumber}) {
    final currentUser = state.user;

    if (currentUser == null) return;

    state = state.copyWith(
      user: currentUser.copyWith(name: name, phoneNumber: phoneNumber),
    );
  }

  Future<void> getMe() async {
    try {
      debugPrint('[getMe] Started');

      debugPrint('[getMe] Calling repository.getMe()');
      final response = await repository.getMe();

      debugPrint('[getMe] API success: ${response.success}');
      debugPrint('[getMe] API message: ${response.message}');
      debugPrint('[getMe] Data is null: ${response.data == null}');

      if (!response.success || response.data == null) {
        debugPrint('[getMe] API failed or data is null');
        throw ApiException(message: response.message);
      }

      debugPrint('[getMe] Converting response data to entity');

      final user = response.data!.toEntity();

      debugPrint('[getMe] User entity created successfully');
      debugPrint('[getMe] User ID: ${user.id}');
      debugPrint('[getMe] User name: ${user.name}');
      debugPrint('[getMe] User role: ${user.role}');
      debugPrint('[getMe] User staffId: ${user.staffId}');

      debugPrint('[getMe] Updating auth state');

      state = state.copyWith(isAuthenticated: true, user: user);

      debugPrint('[getMe] Auth state updated successfully');
    } catch (e, stackTrace) {
      debugPrint('[getMe] ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    }
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
