import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../../../../core/constants/supabase_tables.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/models/user.dart' as app_user;
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/database_service.dart';
import '../../../../core/services/local_storage_service.dart';
import 'auth_state.dart';

/// Auth Provider for managing authentication state
///
/// **Functional Requirements**: Section 3.5.3 - Feature Providers
/// Reference: docs/Core_development_component_identification.md
///
/// Features:
/// - Authentication state management (user, session)
/// - Login/logout methods
/// - OAuth flow (Google, Facebook)
/// - Biometric authentication
/// - Auto-refresh session
/// - Session persistence
///
/// Dependencies: AuthService, DatabaseService, LocalStorageService

/// Auth Provider Notifier
class AuthNotifier extends Notifier<AuthState> {
  final LocalAuthentication _localAuth = LocalAuthentication();
  StreamSubscription<supabase.AuthState>? _authSubscription;

  @override
  AuthState build() {
    final authService = ref.read(authServiceProvider);
    final databaseService = ref.read(databaseServiceProvider);
    final localStorage = ref.read(localStorageServiceProvider);

    _initialize(authService, databaseService, localStorage);

    ref.onDispose(() {
      _authSubscription?.cancel();
    });

    if (authService.currentUser != null) {
      return const AuthState.loading();
    }
    return const AuthState.unauthenticated();
  }

  // Configuration
  static const String _sessionKey = 'auth_session';
  static const String _biometricEnabledKey = 'biometric_enabled';
  static const String _dismissedAnnouncementsCachePrefix =
      'dismissed_announcements_';

  // ==========================================
  // Initialization
  // ==========================================

  /// Initialize auth state
  void _initialize(
    AuthService authService,
    DatabaseService databaseService,
    LocalStorageService localStorage,
  ) {
    // Listen to auth state changes
    _authSubscription = authService.authStateChanges.listen((authState) {
      _handleAuthStateChange(
        authState,
        authService,
        databaseService,
        localStorage,
      );
    });

    // Check current auth state
    final currentUser = authService.currentUser;
    if (currentUser != null) {
      _loadUserProfile(currentUser, databaseService, localStorage);
    }
  }

  /// Handle auth state changes
  void _handleAuthStateChange(
    supabase.AuthState authState,
    AuthService authService,
    DatabaseService databaseService,
    LocalStorageService localStorage,
  ) async {
    final user = authState.session?.user;

    if (user != null) {
      await _loadUserProfile(
        user,
        databaseService,
        localStorage,
        session: authState.session,
      );
    } else {
      state = const AuthState.unauthenticated();
    }
  }

  /// Load user profile from database
  Future<void> _loadUserProfile(
    supabase.User user,
    DatabaseService databaseService,
    LocalStorageService localStorage, {
    supabase.Session? session,
  }) async {
    try {
      state = const AuthState.loading();

      // Sign-up with email verification can yield a user without a session.
      // In that state, querying RLS-protected tables would fail (401/42501).
      final authService = ref.read(authServiceProvider);
      final effectiveSession = session ??
          (authService.currentUser != null ? authService.currentSession : null);

      if (effectiveSession == null) {
        state = const AuthState.unauthenticated();
        debugPrint('ℹ️ No active session yet; skipping profile load');
        return;
      }

      // Fetch user model from database
      dynamic response;
      try {
        response = await databaseService
            .select(SupabaseTables.userProfiles)
            .eq(SupabaseTables.userId, user.id)
            .maybeSingle();
      } on supabase.PostgrestException catch (e) {
        final message = e.message.toLowerCase();
        final isPermissionDenied =
            e.code == '42501' || message.contains('permission denied');

        if (!isPermissionDenied) {
          rethrow;
        }

        // Continue authenticated with a null profile model.
        debugPrint(
          '⚠️ Profiles access denied during profile hydration; '
          'continuing without user model',
        );
      }
      if (!ref.mounted) return;

      app_user.User? userModel;
      if (response != null) {
        userModel = app_user.User.fromJson(response);
      }

      state = AuthState.authenticated(
        user: user,
        session: effectiveSession,
        userModel: userModel,
      );

      // Persist session
      await _persistSession(effectiveSession, localStorage);
      if (!ref.mounted) return;

      debugPrint('✅ User profile loaded: ${user.id}');
    } catch (e) {
      if (!ref.mounted) return;
      debugPrint('❌ Failed to load user profile: $e');
      state = AuthState.error('Failed to load user profile: $e');
    }
  }

  // ==========================================
  // Authentication Methods
  // ==========================================

  /// Sign in with email and password
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      state = const AuthState.loading();

      final authService = ref.read(authServiceProvider);
      final databaseService = ref.read(databaseServiceProvider);
      final localStorage = ref.read(localStorageServiceProvider);

      final response = await authService.signInWithEmail(
        email: email,
        password: password,
      );
      if (!ref.mounted) return;

      if (response.user != null) {
        await _loadUserProfile(
          response.user!,
          databaseService,
          localStorage,
          session: response.session,
        );
      } else {
        state = const AuthState.error('Sign in failed');
      }
    } catch (e) {
      if (!ref.mounted) return;
      debugPrint('❌ Sign in error: $e');
      state = AuthState.error(e.toString());
    }
  }

  /// Sign up with email and password
  Future<bool> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      state = const AuthState.loading();

      final authService = ref.read(authServiceProvider);
      final databaseService = ref.read(databaseServiceProvider);
      final localStorage = ref.read(localStorageServiceProvider);

      final response = await authService.signUpWithEmail(
        email: email,
        password: password,
        displayName: displayName,
      );
      if (!ref.mounted) return false;

      if (response.user != null && response.session != null) {
        await _loadUserProfile(
          response.user!,
          databaseService,
          localStorage,
          session: response.session,
        );
        return state.isAuthenticated;
      }

      if (response.user != null && response.session == null) {
        // Typical email-confirmation path: account created, no session yet.
        state = const AuthState.unauthenticated();
        debugPrint('✅ Sign up created; awaiting email verification');
        return true;
      } else {
        state = const AuthState.error('Sign up failed');
        return false;
      }
    } catch (e) {
      if (!ref.mounted) return false;
      debugPrint('❌ Sign up error: $e');
      state = AuthState.error(e.toString());
      return false;
    }
  }

  /// Resend signup verification without an active session (#23).
  Future<bool> resendSignupVerificationEmail(String email) async {
    try {
      await ref.read(authServiceProvider).resendSignupVerificationEmail(email);
      return true;
    } catch (e) {
      if (!ref.mounted) return false;
      debugPrint('❌ Resend verification error: $e');
      state = AuthState.error(e.toString());
      return false;
    }
  }

  /// Sign in with Google
  Future<void> signInWithGoogle() async {
    try {
      state = const AuthState.loading();

      final authService = ref.read(authServiceProvider);
      final databaseService = ref.read(databaseServiceProvider);
      final localStorage = ref.read(localStorageServiceProvider);

      final response = await authService.signInWithGoogle();
      if (!ref.mounted) return;

      if (response?.user != null) {
        await _loadUserProfile(
          response!.user!,
          databaseService,
          localStorage,
          session: response.session,
        );
      } else {
        state = const AuthState.error('Google sign in failed');
      }
    } catch (e) {
      if (!ref.mounted) return;
      debugPrint('❌ Google sign in error: $e');
      state = AuthState.error(e.toString());
    }
  }

  /// Sign in with Facebook
  Future<void> signInWithFacebook() async {
    try {
      state = const AuthState.loading();

      final authService = ref.read(authServiceProvider);
      final databaseService = ref.read(databaseServiceProvider);
      final localStorage = ref.read(localStorageServiceProvider);

      final response = await authService.signInWithFacebook();
      if (!ref.mounted) return;

      if (response?.user != null) {
        await _loadUserProfile(
          response!.user!,
          databaseService,
          localStorage,
          session: response.session,
        );
      } else {
        state = const AuthState.error('Facebook sign in failed');
      }
    } catch (e) {
      if (!ref.mounted) return;
      debugPrint('❌ Facebook sign in error: $e');
      state = AuthState.error(e.toString());
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      state = const AuthState.loading();

      final authService = ref.read(authServiceProvider);
      final localStorage = ref.read(localStorageServiceProvider);
      final cacheService = ref.read(cacheServiceProvider);
      final offlineCacheManager = ref.read(offlineCacheManagerProvider);

      final preservedCache = <String, dynamic>{};
      if (cacheService.isInitialized) {
        final keysToPreserve = cacheService
            .getAllKeys()
            .where((key) => key.startsWith(_dismissedAnnouncementsCachePrefix))
            .toList();

        for (final key in keysToPreserve) {
          final value = await cacheService.get<dynamic>(key);
          if (value != null) {
            preservedCache[key] = value;
          }
        }
      }

      await authService.signOut();

      // Perform comprehensive data wipe across all persistent storage
      if (localStorage.isInitialized) {
        await localStorage.clearAll();
      }
      if (cacheService.isInitialized) {
        await cacheService.clear();
        for (final entry in preservedCache.entries) {
          await cacheService.put(entry.key, entry.value);
        }
      }
      if (offlineCacheManager.isInitialized) {
        await offlineCacheManager.clearQueue();
      }

      if (!ref.mounted) return;

      state = const AuthState.unauthenticated();
      debugPrint('✅ User signed out and local data wiped completely');
    } catch (e) {
      if (!ref.mounted) return;
      debugPrint('❌ Sign out error: $e');
      state = AuthState.error(e.toString());
    }
  }

  /// Reset password
  Future<void> resetPassword(String email) async {
    try {
      final authService = ref.read(authServiceProvider);
      await authService.resetPassword(email);
      debugPrint('✅ Password reset email sent');
    } catch (e) {
      debugPrint('❌ Password reset error: $e');
      throw Exception(e.toString());
    }
  }

  // ==========================================
  // Biometric Authentication
  // ==========================================

  /// Check if biometric authentication is available
  Future<bool> isBiometricAvailable() async {
    try {
      return await _localAuth.canCheckBiometrics;
    } catch (e) {
      debugPrint('❌ Failed to check biometrics: $e');
      return false;
    }
  }

  /// Enable biometric authentication
  Future<bool> enableBiometric() async {
    try {
      final localStorage = ref.read(localStorageServiceProvider);
      final isAvailable = await isBiometricAvailable();
      if (!isAvailable) return false;

      final authenticated = await _localAuth.authenticate(
        localizedReason: 'Enable biometric authentication',
      );

      if (authenticated) {
        await localStorage.setBool(_biometricEnabledKey, true);
        debugPrint('✅ Biometric authentication enabled');
        return true;
      }

      return false;
    } catch (e) {
      debugPrint('❌ Failed to enable biometric: $e');
      return false;
    }
  }

  /// Disable biometric authentication
  Future<void> disableBiometric() async {
    final localStorage = ref.read(localStorageServiceProvider);
    await localStorage.remove(_biometricEnabledKey);
    debugPrint('✅ Biometric authentication disabled');
  }

  /// Check if biometric is enabled
  Future<bool> isBiometricEnabled() async {
    final localStorage = ref.read(localStorageServiceProvider);
    return localStorage.getBool(_biometricEnabledKey) ?? false;
  }

  /// Authenticate with biometric
  Future<bool> authenticateWithBiometric() async {
    try {
      final isEnabled = await isBiometricEnabled();
      if (!isEnabled) return false;

      return await _localAuth.authenticate(
        localizedReason: 'Authenticate to access the app',
      );
    } catch (e) {
      debugPrint('❌ Biometric authentication failed: $e');
      return false;
    }
  }

  // ==========================================
  // Session Management
  // ==========================================

  /// Persist session to local storage
  Future<void> _persistSession(
    supabase.Session session,
    LocalStorageService localStorage,
  ) async {
    if (!localStorage.isInitialized) return;

    try {
      final sessionData = {
        'access_token': session.accessToken,
        'refresh_token': session.refreshToken,
        'expires_at': session.expiresAt,
        'user_id': session.user.id,
      };

      await localStorage.setObject(_sessionKey, sessionData);
      debugPrint('✅ Session persisted');
    } catch (e) {
      debugPrint('⚠️  Failed to persist session: $e');
    }
  }

  /// Refresh session
  Future<void> refreshSession() async {
    try {
      final authService = ref.read(authServiceProvider);
      final databaseService = ref.read(databaseServiceProvider);
      final localStorage = ref.read(localStorageServiceProvider);

      // Get current session from Supabase
      final currentSession = authService.currentSession;
      if (currentSession?.user != null) {
        await _loadUserProfile(
          currentSession!.user,
          databaseService,
          localStorage,
          session: currentSession,
        );
        if (!ref.mounted) return;
      }
      debugPrint('✅ Session refreshed');
    } catch (e) {
      if (!ref.mounted) return;
      debugPrint('❌ Session refresh error: $e');
      state = AuthState.error(e.toString());
    }
  }
}

/// Auth provider
///
/// Usage:
/// ```dart
/// final authState = ref.watch(authProvider);
/// final notifier = ref.read(authProvider.notifier);
/// await notifier.signInWithEmail(email: 'user@example.com', password: 'password');
/// ```
final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

/// Convenience provider for checking if user is authenticated (UI + features).
final isAuthenticatedProvider = Provider<bool>((ref) {
  final authState = ref.watch(authProvider);
  return authState.status == AuthStatus.authenticated;
});

/// True once initial session/profile hydration has finished (not [AuthStatus.loading]).
final isAuthHydratedProvider = Provider<bool>((ref) {
  final authState = ref.watch(authProvider);
  return authState.status != AuthStatus.loading;
});

/// Strict auth for GoRouter redirects — never treat loading/session alone as signed-in.
final isAuthenticatedForRoutingProvider = Provider<bool>((ref) {
  if (!ref.watch(isAuthHydratedProvider)) return false;
  return ref.watch(isAuthenticatedProvider);
});

/// Convenience provider for getting current user
final currentAuthUserProvider = Provider<supabase.User?>((ref) {
  final authState = ref.watch(authProvider);
  return authState.user;
});
