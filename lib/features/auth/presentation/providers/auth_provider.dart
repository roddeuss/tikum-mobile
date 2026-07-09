import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';

enum AuthStatus { initial, authenticated, unauthenticated, loading }

class AuthState {
  final AuthStatus status;
  final String? errorMessage;
  final bool sessionExpired;

  const AuthState({
    this.status = AuthStatus.initial,
    this.errorMessage,
    this.sessionExpired = false,
  });

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isLoading => status == AuthStatus.loading;

  AuthState copyWith({
    AuthStatus? status,
    String? errorMessage,
    bool? sessionExpired,
  }) {
    return AuthState(
      status: status ?? this.status,
      errorMessage: errorMessage,
      sessionExpired: sessionExpired ?? this.sessionExpired,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final ApiClient _apiClient;

  AuthNotifier(this._apiClient) : super(const AuthState()) {
    _apiClient.onSessionExpired = _forceExpire;
    _checkSession();
  }

  void _forceExpire() {
    state = state.copyWith(
      status: AuthStatus.unauthenticated,
      sessionExpired: true,
    );
  }

  Future<void> _checkSession() async {
    final hasSession = await _apiClient.hasValidSession();
    state = state.copyWith(
      status: hasSession ? AuthStatus.authenticated : AuthStatus.unauthenticated,
    );
  }

  Future<void> register({
    required String email,
    required String password,
    required String fullName,
    required String birthDate,
    String? city,
    String? phoneNumber,
  }) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    try {
      final response = await _apiClient.dio.post('/auth/register', data: {
        'email': email,
        'password': password,
        'fullName': fullName,
        'birthDate': birthDate,
        if (city != null && city.isNotEmpty) 'city': city,
        if (phoneNumber != null && phoneNumber.isNotEmpty) 'phoneNumber': phoneNumber,
      });

      final data = response.data['data'];
      await _apiClient.setTokens(
        accessToken: data['accessToken'],
        refreshToken: data['refreshToken'],
        userId: data['user']['id'],
      );
      state = state.copyWith(status: AuthStatus.authenticated, sessionExpired: false);
    } on Exception catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage: _extractError(e),
      );
    }
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    try {
      final response = await _apiClient.dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });

      final data = response.data['data'];
      await _apiClient.setTokens(
        accessToken: data['accessToken'],
        refreshToken: data['refreshToken'],
        userId: data['user']['id'],
      );
      state = state.copyWith(status: AuthStatus.authenticated, sessionExpired: false);
    } on Exception catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage: _extractError(e),
      );
    }
  }

  Future<void> logout() async {
    try {
      await _apiClient.dio.post('/auth/logout');
    } on Exception {
      // ignore
    }
    await _apiClient.clearTokens();
    state = state.copyWith(status: AuthStatus.unauthenticated, sessionExpired: false);
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }

  void clearSessionExpired() {
    state = state.copyWith(sessionExpired: false);
  }

  String _extractError(Exception e) {
    if (e is DioException) {
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        return 'Gagal koneksi ke server. Pastikan backend running.';
      }
      if (e.response?.data != null) {
        final msg = e.response?.data['message'];
        if (msg is String) return msg;
        if (msg is List && msg.isNotEmpty) return msg.first.toString();
      }
    }
    return 'Terjadi kesalahan. Coba lagi.';
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ApiClient.instance);
});
