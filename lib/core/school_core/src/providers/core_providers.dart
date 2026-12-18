import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../constants/app_roles.dart';
import '../models/auth_session.dart';
import '../network/api_client.dart';
import '../storage/session_storage.dart';

/// Overridden in each app's main.dart.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden in main()');
});

final appConfigProvider = Provider<AppConfig>((ref) {
  throw UnimplementedError('appConfigProvider must be overridden in main()');
});

final appPrefixProvider = Provider<String>((ref) => 'school_saas');

final sessionStorageProvider = Provider<SessionStorage>((ref) {
  return SessionStorage(
    prefs: ref.watch(sharedPreferencesProvider),
    appPrefix: ref.watch(appPrefixProvider),
  );
});

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(
    storage: ref.watch(sessionStorageProvider),
    prefs: ref.watch(sharedPreferencesProvider),
  );
});

class AuthState {
  final AuthSession? session;
  final bool isLoading;
  final String? error;

  const AuthState({
    this.session,
    this.isLoading = false,
    this.error,
  });

  bool get isAuthenticated => session != null && session!.token.isNotEmpty;

  AuthState copyWith({
    AuthSession? session,
    bool clearSession = false,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return AuthState(
      session: clearSession ? null : (session ?? this.session),
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final ApiClient _api;
  final SessionStorage _storage;
  final AppConfig _config;

  AuthNotifier({
    required ApiClient api,
    required SessionStorage storage,
    required AppConfig config,
  })  : _api = api,
        _storage = storage,
        _config = config,
        super(const AuthState(isLoading: true)) {
    _api.onSessionExpired = () {
      logout();
    };
    restore();
  }

  Future<void> restore() async {
    final restored = await _storage.restoreSession();
    if (restored != null && AppRoles.matchesAny(restored.role, _config.allowedRoles)) {
      state = AuthState(session: restored, isLoading: false);
    } else {
      state = const AuthState(isLoading: false);
    }
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final session = await _api.login(email: email, password: password);
      if (!AppRoles.matchesAny(session.role, _config.allowedRoles)) {
        state = state.copyWith(
          isLoading: false,
          error: 'This app is restricted to: ${_config.allowedRoles.join(", ")}. Your role is "${session.role}".',
        );
        return false;
      }
      await _storage.saveSession(session);
      state = AuthState(session: session, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<void> logout() async {
    await _storage.clear();
    state = const AuthState(isLoading: false);
  }

  /// Saves the school name found in the dashboard response into the session.
  Future<void> updateSchoolName(String schoolName) async {
    final current = state.session;
    final trimmed = schoolName.trim();
    if (current == null || trimmed.isEmpty || current.schoolName == trimmed) return;
    final updated = current.withSchoolName(trimmed);
    state = state.copyWith(session: updated);
    await _storage.saveSession(updated);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    api: ref.watch(apiClientProvider),
    storage: ref.watch(sessionStorageProvider),
    config: ref.watch(appConfigProvider),
  );
});
