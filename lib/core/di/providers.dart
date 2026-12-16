import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../network/supabase_client.dart';
import '../services/analytics_service.dart';
import '../services/auth_service.dart';
import '../services/cache_service.dart';
import '../services/database_service.dart';
import '../services/local_storage_service.dart';
import '../services/notification_service.dart';
import '../services/observability_service.dart';
import '../services/offline_cache_manager.dart';
import '../services/realtime_service.dart';
import '../services/realtime_subscription_manager.dart';
import '../services/storage_service.dart';
import '../services/app_initialization_service.dart';
import '../services/deep_link_service.dart';
import '../services/sync_manager.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import 'network_status_notifier.dart';
import 'connectivity_wrapper.dart';

/// Global providers for dependency injection throughout the app
///
/// **Functional Requirements**: Section 3.5.1 - Core Providers
/// Reference: docs/Core_development_component_identification.md
///
/// This file centralizes all singleton providers for core services:
/// - Supabase client and auth service
/// - Cache and storage services
/// - Database and realtime services
/// - Analytics and observability services
///
/// Provider Types:
/// - Provider: For immutable values and stateless services
/// - StateProvider: For simple mutable state
/// - FutureProvider: For async initialization
///
/// Dependencies: All core services (AuthService, CacheService, etc.)

// ==========================================
// Supabase Core Providers
// ==========================================

/// Provides the Supabase client instance
///
/// This is the foundation for all Supabase operations.
/// Auto-dispose is disabled as this should live for the app lifetime.
/// Throws StateError if Supabase is not initialized.
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  if (!SupabaseClientManager.isInitialized) {
    throw StateError(
      'Supabase not initialized. Call SupabaseClientManager.initialize() first.',
    );
  }
  return SupabaseClientManager.instance;
});

/// Provides the authentication service
///
/// Handles user authentication, OAuth flows, and session management.
/// Singleton pattern - one instance for the entire app.
final authServiceProvider = Provider<AuthService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  final analytics = ref.watch(analyticsServiceProvider);
  return AuthService(supabase: client, analytics: analytics);
});

// ==========================================
// Data Services Providers
// ==========================================

/// Provides the database service
///
/// Handles all database queries, transactions, and RLS validation.
final databaseServiceProvider = Provider<DatabaseService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return DatabaseService(client);
});

/// Provides the cache service
///
/// Manages local data caching with TTL and invalidation support.
/// Must be initialized before use.
final cacheServiceProvider = Provider<CacheService>((ref) {
  return CacheService();
});

/// Provides the offline cache manager
///
/// Manages the queue of offline operations and conflict resolution.
/// Relies on cacheServiceProvider for local data caching.
final offlineCacheManagerProvider = Provider<OfflineCacheManager>((ref) {
  final cacheService = ref.watch(cacheServiceProvider);
  return OfflineCacheManager(cacheService: cacheService);
});

/// Provides the local storage service
///
/// Handles persistent local storage using SharedPreferences and Hive.
/// Must be initialized before use.
final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService();
});

/// Provides the storage service
///
/// Manages file uploads, downloads, and Supabase storage operations.
final storageServiceProvider = Provider<StorageService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  final analytics = ref.watch(analyticsServiceProvider);
  return StorageService(supabase: client, analytics: analytics);
});

// ==========================================
// Real-Time & Notifications
// ==========================================

/// Provides the realtime service
///
/// Handles Supabase realtime subscriptions and updates.
final realtimeServiceProvider = Provider<RealtimeService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return RealtimeService(client);
});

/// Provides the realtime subscription manager
///
/// Manages real-time subscriptions safely within Riverpod lifecycle callbacks.
/// Addresses Riverpod's constraint preventing ref.read() in onDispose().
final realtimeSubscriptionManagerProvider =
    Provider<RealtimeSubscriptionManager>((ref) {
  return RealtimeSubscriptionManager();
});

/// Provides the notification service
///
/// Manages push notifications via OneSignal.
/// Singleton pattern - accessed via NotificationService.instance.
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService.instance;
});

/// Provides the sync manager
///
/// Wraps [SyncManager] in a Riverpod [Provider], initialises its background
/// sync timer on first access, and disposes it when the provider is destroyed.
final syncManagerProvider = Provider<SyncManager>((ref) {
  final realtimeService = ref.watch(realtimeServiceProvider);
  final manager = SyncManager(realtimeService: realtimeService);
  unawaited(manager.initialize());
  ref.onDispose(() => unawaited(manager.dispose()));
  return manager;
});

/// Provides a thin wrapper around [Connectivity] for testability.
///
/// Override this in tests with a [FakeConnectivityWrapper] to control the
/// stream without hitting platform channels.
final connectivityWrapperProvider = Provider<ConnectivityWrapper>(
  (ref) => DefaultConnectivityWrapper(),
);

/// Provides the current online/offline status.
///
/// Backed by [NetworkStatusNotifier] which monitors [Connectivity] streams.
/// Intentionally NOT autoDispose — must survive screen navigation so it can
/// detect reconnection events throughout the entire app session.
final isOnlineProvider = NotifierProvider<NetworkStatusNotifier, bool>(
  NetworkStatusNotifier.new,
);

// ==========================================
// Monitoring & Analytics
// ==========================================

/// Provides the analytics service
///
/// Tracks user events and app usage via Firebase Analytics.
/// Singleton pattern - accessed via AnalyticsService.instance.
final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  return AnalyticsService.instance;
});

/// Provides the observability service
///
/// Handles error reporting and crash logging via Firebase Crashlytics.
final observabilityServiceProvider = Provider<ObservabilityService>((ref) {
  return ObservabilityService();
});

// ==========================================
// Auth State Provider
// ==========================================

/// Provides the current authentication state
///
/// Stream provider that emits auth state changes.
/// Auto-disposes when no longer watched.
final authStateProvider = StreamProvider<AuthState>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.authStateChanges;
});

/// Provides the current authenticated user
///
/// Returns null if not authenticated.
/// Depends on authStateProvider to automatically update.
final currentUserProvider = Provider<User?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (state) => state.session?.user,
    loading: () => null,
    error: (_, __) => null,
  );
});

// ==========================================
// Initialization State Provider
// ==========================================

/// Provider for tracking app initialization state
///
/// Manages third-party bootstrapping and local cache/storage readiness.
/// Returns true when all services are initialized and ready.
///
/// **Issue #3.21 Fix**: Changed ref.read() to ref.watch() for reactivity
final appInitializationProvider = FutureProvider<bool>((ref) async {
  final result = await AppInitializationService.initialize();
  if (!result.success) {
    throw StateError(result.criticalError ?? 'Initialization failed');
  }

  await DeepLinkService.processPendingAuthCallback();

  if (result.hasWarnings) {
    // Optional services should not block app startup.
    final names = result.warnings.join(', ');
    debugPrint('⚠️ Optional startup integrations failed: $names');
  }

  // Eagerly activate background sync + connectivity monitoring after Supabase
  // is initialized (syncManagerProvider depends on supabaseClientProvider).
  ref.read(syncManagerProvider);
  ref.read(isOnlineProvider);

  // Initialize cache service - using ref.watch for reactivity
  final cacheService = ref.watch(cacheServiceProvider);
  if (!cacheService.isInitialized) {
    await cacheService.initialize();
  }

  // Initialize local storage service - using ref.watch for reactivity
  final localStorageService = ref.watch(localStorageServiceProvider);
  if (!localStorageService.isInitialized) {
    await localStorageService.initialize();
  }

  return true;
});

/// True when init, local storage, and auth hydration are done — safe for route guards.
final appStartupReadyProvider = Provider<bool>((ref) {
  final init = ref.watch(appInitializationProvider);
  if (init.isLoading || init.hasError || init.value != true) {
    return false;
  }
  final storage = ref.read(localStorageServiceProvider);
  if (!storage.isInitialized) return false;
  return ref.watch(isAuthHydratedProvider);
});

// ==========================================
// Helper Providers for Testing
// ==========================================

/// Provider family for creating scoped providers
///
/// Example usage:
/// ```dart
/// final myProvider = scopedProvider('my-scope');
/// ```
final scopedProvider = Provider.family<String, String>((ref, scope) {
  return scope;
});

/// Auto-dispose provider example
///
/// This provider automatically disposes when no longer used.
/// Useful for temporary data or one-off operations.
final autoDisposeExampleProvider = Provider.autoDispose<String>((ref) {
  // Clean up resources when disposed
  ref.onDispose(() {
    // Cleanup logic here
  });
  return 'auto-dispose-example';
});

// ==========================================
// Navigation State Providers
// ==========================================

/// Tracks the currently selected baby profile ID across all shell tabs.
///
/// Set this whenever the user switches the active baby profile (e.g. from the
/// home screen dropdown or the profile switcher) so every tab can react without
/// requiring constructor params or route extras.
class SelectedBabyProfileNotifier extends Notifier<String?> {
  @override
  String? build() {
    final localStorage = ref.read(localStorageServiceProvider);
    if (!localStorage.isInitialized) {
      return null;
    }
    return localStorage.selectedBabyProfileId;
  }

  /// Update the currently selected baby profile ID.
  void select(String? id) {
    state = id;

    final localStorage = ref.read(localStorageServiceProvider);
    if (!localStorage.isInitialized) {
      return;
    }

    unawaited(localStorage.setSelectedBabyProfileId(id));
  }
}

final selectedBabyProfileProvider =
    NotifierProvider<SelectedBabyProfileNotifier, String?>(
  SelectedBabyProfileNotifier.new,
);

// ==========================================
// Tile Providers (imported from tiles/core/providers)
// ==========================================
// Note: Tile providers are exported from this file for convenience
// but implemented in lib/tiles/core/providers/
//
// Import them as needed:
// import '../../tiles/core/providers/tile_config_provider.dart';
// import '../../tiles/core/providers/tile_visibility_provider.dart';
