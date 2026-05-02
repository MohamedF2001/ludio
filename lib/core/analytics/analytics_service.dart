import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

import '../storage/hive_storage.dart';
import 'analytics_events.dart';

/// Service bas niveau pour Firebase Analytics et Crashlytics
class AnalyticsService {
  final FirebaseAnalytics _analytics;
  final FirebaseCrashlytics _crashlytics;

  late final String _anonymousId;

  AnalyticsService({
    FirebaseAnalytics? analytics,
    FirebaseCrashlytics? crashlytics,
  })  : _analytics = analytics ?? FirebaseAnalytics.instance,
        _crashlytics = crashlytics ?? FirebaseCrashlytics.instance {
    _anonymousId = HiveStorage.getOrCreateAnonymousId();
    _crashlytics.setUserIdentifier(_anonymousId);
  }

  /// Log un événement avec les paramètres communs injectés automatiquement
  Future<void> logEvent(
    String name, {
    Map<String, Object>? parameters,
  }) async {
    try {
      final enrichedParams = <String, Object>{
        AnalyticsParams.deviceAnonymousId: _anonymousId,
        ...?parameters,
      };
      await _analytics.logEvent(name: name, parameters: enrichedParams);
    } catch (e, stack) {
      _crashlytics.recordError(e, stack, reason: 'Analytics log failed: $name');
    }
  }

  /// Log une exception dans Crashlytics
  Future<void> recordError(
    dynamic error,
    StackTrace? stack, {
    String? reason,
    bool fatal = false,
  }) async {
    await _crashlytics.recordError(error, stack, reason: reason, fatal: fatal);
  }

  /// Log un message dans Crashlytics (breadcrumb)
  Future<void> log(String message) async {
    await _crashlytics.log(message);
  }
}
