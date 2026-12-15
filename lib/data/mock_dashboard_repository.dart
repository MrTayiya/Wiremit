import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/dashboard_repository.dart';
import '../domain/models.dart';
import 'dashboard_dto.dart';

/// Loads the dashboard from the bundled JSON file after a simulated delay.
/// `shouldFail` is the debug switch: when it returns true the load throws, so
/// the loading and error states can be shown on demand.
class MockDashboardRepository implements DashboardRepository {
  MockDashboardRepository({
    required this.shouldFail,
    this.delay = const Duration(milliseconds: 900),
    AssetBundle? bundle,
    DateTime Function()? clock,
  })  : _bundle = bundle ?? rootBundle,
        _clock = clock ?? DateTime.now;

  static const assetPath = 'assets/data/dashboard.json';

  final bool Function() shouldFail;
  final Duration delay;
  final AssetBundle _bundle;
  final DateTime Function() _clock;

  @override
  Future<DashboardData> load() async {
    await Future<void>.delayed(delay);

    if (shouldFail()) {
      throw const DashboardLoadException('Simulated failure (debug switch).');
    }

    try {
      final raw = await _bundle.loadString(assetPath);
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return DashboardDto.fromJson(json).toDomain(now: _clock());
    } catch (e) {
      throw DashboardLoadException('Could not read dashboard data: $e');
    }
  }
}