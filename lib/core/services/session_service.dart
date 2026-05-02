import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../analytics/analytics_provider.dart';

/// Gère le cycle de vie de session utilisateur et notifie les analytics
class SessionService with WidgetsBindingObserver {
  final Ref _ref;
  DateTime? _sessionStart;
  Timer? _pingTimer;

  SessionService(this._ref) {
    WidgetsBinding.instance.addObserver(this);
    _onAppStart();
  }

  void _onAppStart() {
    _sessionStart = DateTime.now();
    _ref.read(analyticsRepositoryProvider).logAppOpened();
    _ref.read(analyticsRepositoryProvider).logSessionStarted();
    // Ping toutes les 5 minutes pour mesurer la durée
    _pingTimer = Timer.periodic(const Duration(minutes: 5), (_) {
      _logProgress();
    });
  }

  void _logProgress() {
    if (_sessionStart == null) return;
    final duration = DateTime.now().difference(_sessionStart!);
    _ref.read(analyticsRepositoryProvider).logSessionEnded(
          durationSeconds: duration.inSeconds,
        );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _sessionStart = DateTime.now();
        _ref.read(analyticsRepositoryProvider).logSessionStarted();
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _logProgress();
        break;
      default:
        break;
    }
  }

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pingTimer?.cancel();
    _logProgress();
  }
}

final sessionServiceProvider = Provider<SessionService>(
  (ref) {
    final service = SessionService(ref);
    ref.onDispose(service.dispose);
    return service;
  },
);
