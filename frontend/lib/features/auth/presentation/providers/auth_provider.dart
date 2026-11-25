import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/storage/token_storage.dart';
import '../../data/models/user_model.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated }

class AuthState {
  final AuthStatus status;
  final UserModel? user;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.errorMessage,
  });

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isLoading => status == AuthStatus.loading;

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final ApiClient _apiClient = ApiClient();

  AuthNotifier() : super(const AuthState()) {
    _apiClient.onUnauthorized = () {
      state = state.copyWith(status: AuthStatus.unauthenticated, user: null);
    };
    checkAuthStatus();
  }

  /// Memeriksa status login saat aplikasi baru dibuka
  Future<void> checkAuthStatus() async {
    final hasToken = await TokenStorage.hasToken();
    if (!hasToken) {
      state = state.copyWith(status: AuthStatus.unauthenticated);
      return;
    }

    try {
      final response = await _apiClient.dio.get('/v1/auth/me');
      if (response.statusCode == 200 && response.data['success'] == true) {
        final user = UserModel.fromJson(response.data['data']);
        state = state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          errorMessage: null,
        );
      } else {
        await TokenStorage.clearToken();
        state = state.copyWith(status: AuthStatus.unauthenticated);
      }
    } catch (_) {
      // Jika offline atau token invalid
      await TokenStorage.clearToken();
      state = state.copyWith(status: AuthStatus.unauthenticated);
    }
  }

  /// Login dengan email & password
  Future<bool> login(String email, String password) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);

    try {
      final response = await _apiClient.dio.post('/v1/auth/login', data: {
        'email': email.trim(),
        'password': password,
      });

      if (response.statusCode == 200 && response.data['success'] == true) {
        final token = response.data['data']['token'] as String;
        final user = UserModel.fromJson(response.data['data']['user']);

        await TokenStorage.saveToken(token);

        state = state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          errorMessage: null,
        );
        return true;
      }
    } catch (e) {
      final message = ApiClient.extractErrorMessage(e);
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage: message,
      );
    }
    return false;
  }

  /// Registrasi akun baru
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    String currency = 'IDR',
  }) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);

    try {
      final response = await _apiClient.dio.post('/v1/auth/register', data: {
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
        'password_confirmation': passwordConfirmation,
        'currency': currency,
      });

      if (response.statusCode == 201 && response.data['success'] == true) {
        final token = response.data['data']['token'] as String;
        final user = UserModel.fromJson(response.data['data']['user']);

        await TokenStorage.saveToken(token);

        state = state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          errorMessage: null,
        );
        return true;
      }
    } catch (e) {
      final message = ApiClient.extractErrorMessage(e);
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage: message,
      );
    }
    return false;
  }

  /// Memperbarui profil dan preferensi pengguna
  Future<bool> updateProfile({
    String? name,
    String? currency,
    bool? emailReminderEnabled,
  }) async {
    try {
      final payload = <String, dynamic>{};
      if (name != null) payload['name'] = name.trim();
      if (currency != null) payload['currency'] = currency;
      if (emailReminderEnabled != null) payload['email_reminder_enabled'] = emailReminderEnabled;

      final response = await _apiClient.dio.put('/v1/auth/profile', data: payload);
      if (response.statusCode == 200 && response.data['success'] == true) {
        final updatedUser = UserModel.fromJson(response.data['data']);
        state = state.copyWith(user: updatedUser);
        return true;
      }
    } catch (e) {
      state = state.copyWith(errorMessage: ApiClient.extractErrorMessage(e));
    }
    return false;
  }

  /// Logout dan hapus token
  Future<void> logout() async {
    try {
      await _apiClient.dio.post('/v1/auth/logout');
    } catch (_) {}

    await NotificationService().cancelAll();
    await TokenStorage.clearToken();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
