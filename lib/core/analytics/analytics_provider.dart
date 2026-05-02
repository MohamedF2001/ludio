import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'analytics_repository.dart';
import 'analytics_service.dart';

final analyticsServiceProvider = Provider<AnalyticsService>(
  (ref) => AnalyticsService(),
);

final analyticsRepositoryProvider = Provider<AnalyticsRepository>(
  (ref) => AnalyticsRepository(ref.watch(analyticsServiceProvider)),
);
