import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/debug_flags.dart';
import '../domain/dashboard_repository.dart';
import 'mock_dashboard_repository.dart';

/// The only place that chooses which implementation the app uses.
final dashboardRepositoryProvider = Provider<DashboardRepository>(
  (ref) => MockDashboardRepository(
    shouldFail: () => ref.read(debugFlagsProvider).failDashboard,
  ),
);