import 'models.dart';

/// Where the dashboard data comes from. Screens and state only know this
/// interface, so the mock can be swapped for a real backend later.
abstract interface class DashboardRepository {
  Future<DashboardData> load();
}

/// The one error the UI has to handle when the dashboard can't be loaded.
class DashboardLoadException implements Exception {
  const DashboardLoadException(this.message);

  final String message;

  @override
  String toString() => 'DashboardLoadException: $message';
}