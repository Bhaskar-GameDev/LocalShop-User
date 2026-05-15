import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/services/token_service.dart';
import '../data/repositories/auth_repository.dart';

final authRepositoryProvider = Provider((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return AuthRepository(apiClient);
});

class AuthState {
  final bool isLoading;
  final String? error;
  final bool isAuthenticated;
  final String? userName;

  AuthState({
    this.isLoading = false,
    this.error,
    this.isAuthenticated = false,
    this.userName,
  });

  AuthState copyWith({
    bool? isLoading,
    String? error,
    bool? isAuthenticated,
    String? userName,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      userName: userName ?? this.userName,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    // Schedule check for next frame to avoid state update during build
    Future.microtask(() => _checkAuthStatus());
    return AuthState();
  }

  AuthRepository get _repository => ref.read(authRepositoryProvider);
  TokenService get _tokenService => ref.read(tokenServiceProvider);

  Future<void> _checkAuthStatus() async {
    final hasToken = await _tokenService.hasToken();
    if (hasToken) {
      state = state.copyWith(isAuthenticated: true);
    }
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.login(email, password);
      if (response.success && response.data != null) {
        final token = response.data!['access_token'] as String;
        await _tokenService.saveToken(token);
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: true,
          userName: response.data!['user']['full_name'] as String?,
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    required String phoneNumber,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.register(
        fullName: fullName,
        email: email,
        password: password,
        phoneNumber: phoneNumber,
      );
      if (response.success && response.data != null) {
        final token = response.data!['access_token'] as String;
        await _tokenService.saveToken(token);
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: true,
          userName: response.data!['user']['full_name'] as String?,
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> logout() async {
    await _tokenService.deleteToken();
    state = AuthState();
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
