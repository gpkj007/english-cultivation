import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../network/api_client.dart';
import '../models/auth_models.dart';

enum AuthStatus { uninitialized, authenticated, unauthenticated, loading, error }

class AuthState {
  final AuthStatus status;
  final String? accountId;
  final String? error;
  const AuthState({this.status = AuthStatus.uninitialized, this.accountId, this.error});
  AuthState copyWith({AuthStatus? status, String? accountId, String? error}) =>
      AuthState(status: status ?? this.status, accountId: accountId ?? this.accountId, error: error);
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState());

  Future<void> tryAutoLogin() async {
    final token = await apiClient.getToken();
    if (token != null && token.isNotEmpty) {
      state = AuthState(status: AuthStatus.authenticated);
      return;
    }
    final creds = await apiClient.getSavedCredentials();
    if (creds != null) {
      await login(creds['phone']!, creds['password']!);
      return;
    }
    state = AuthState(status: AuthStatus.unauthenticated);
  }

  Future<void> login(String phone, String password) async {
    state = state.copyWith(status: AuthStatus.loading, error: null);
    try {
      final response = await apiClient.post('/auth/login', data: LoginRequest(phone: phone, password: password).toJson());
      final authResp = AuthResponse.fromJson(response.data);
      await apiClient.saveToken(authResp.token);
      await apiClient.saveCredentials(phone, password);
      state = AuthState(status: AuthStatus.authenticated, accountId: authResp.accountId);
    } on DioException catch (e) {
      final msg = e.response?.data?['error'] as String? ?? _networkErrorMessage(e);
      state = state.copyWith(status: AuthStatus.error, error: msg);
    } catch (e) {
      state = state.copyWith(status: AuthStatus.error, error: 'Unexpected error');
    }
  }

  Future<void> register(String phone, String password) async {
    state = state.copyWith(status: AuthStatus.loading, error: null);
    try {
      final response = await apiClient.post('/auth/register', data: RegisterRequest(phone: phone, password: password).toJson());
      final authResp = AuthResponse.fromJson(response.data);
      await apiClient.saveToken(authResp.token);
      await apiClient.saveCredentials(phone, password);
      state = AuthState(status: AuthStatus.authenticated, accountId: authResp.accountId);
    } on DioException catch (e) {
      final msg = e.response?.data?['error'] as String? ?? _networkErrorMessage(e);
      state = state.copyWith(status: AuthStatus.error, error: msg);
    } catch (e) {
      state = state.copyWith(status: AuthStatus.error, error: 'Unexpected error');
    }
  }

  Future<void> logout() async {
    await apiClient.clearToken();
    await apiClient.clearCredentials();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  void clearError() => state = state.copyWith(error: null);

  String _networkErrorMessage(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout) return 'Connection timeout';
    if (e.type == DioExceptionType.receiveTimeout) return 'Server timeout';
    if (e.type == DioExceptionType.connectionError) return 'Network unavailable';
    return 'Network error: ${e.message}';
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) => AuthNotifier());
