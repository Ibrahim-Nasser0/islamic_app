import 'package:flutter/foundation.dart';

import '../../core/routes/routes.dart';
import '../../core/services/native/native_sync_coordinator.dart';
import '../../core/services/notification/notification_service.dart';
import '../settings/data/datasources/settings_local_data_source.dart';

/// Resolved initial navigation instructions for [SplashScreen].
typedef SplashLaunchDestination = ({
  String baseRoute,
  String? pushRoute,
  Map<String, dynamic>? pushArgs,
});

/// Separates launch-route & pending-notification inspection from [SplashScreen] UI.
class SplashRouteResolver {
  final NativeSyncCoordinator? _nativeSync;
  final NotificationService? _notifications;
  final SettingsLocalDataSource _settingsDs;

  SplashRouteResolver({
    NativeSyncCoordinator? nativeSync,
    NotificationService? notifications,
    required SettingsLocalDataSource settingsDs,
  })  : _nativeSync = nativeSync,
        _notifications = notifications,
        _settingsDs = settingsDs;

  /// Checks immediate native/notification launch intents before delayed splash fallback.
  Future<SplashLaunchDestination?> resolveImmediateRoute() async {
    try {
      final nativeRoute = await _nativeSync
          ?.consumeInitialLaunchRoute()
          .timeout(const Duration(seconds: 2), onTimeout: () => null);
      if (nativeRoute != null) {
        final route = nativeRoute['route'] as String;
        final args = nativeRoute['args'] as Map<String, dynamic>?;
        return (
          baseRoute: Routes.home,
          pushRoute: route == Routes.home ? null : route,
          pushArgs: args,
        );
      }

      final pending = _notifications?.consumePendingPayload();
      if (pending != null &&
          (pending.startsWith('adhan:') || pending.startsWith('pre:'))) {
        return (baseRoute: Routes.home, pushRoute: null, pushArgs: null);
      }
      if (pending != null && pending.startsWith('azkar:')) {
        final parts = pending.split(':');
        final categoryId = parts.length > 1 ? parts[1] : 'morning';
        return (
          baseRoute: Routes.home,
          pushRoute: Routes.azkarCategory,
          pushArgs: {'categoryId': categoryId},
        );
      }
    } catch (e, stackTrace) {
      debugPrint('[SplashRouteResolver] Failed resolving launch route: $e\n$stackTrace');
    }
    return null;
  }

  /// Resolves post-animation destination when no launch notification overrides it.
  String resolveFallbackRoute() {
    try {
      return _settingsDs.hasCompletedOnboarding()
          ? Routes.home
          : Routes.onboarding;
    } catch (e, stackTrace) {
      debugPrint('[SplashRouteResolver] Failed reading onboarding status: $e\n$stackTrace');
      return Routes.onboarding;
    }
  }
}
