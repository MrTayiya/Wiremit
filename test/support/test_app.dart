import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wiremit/core/device_auth.dart';
import 'package:wiremit/core/preferences.dart';
import 'package:wiremit/data/repositories.dart';
import 'package:wiremit/domain/dashboard_repository.dart';
import 'package:wiremit/domain/models.dart';
import 'package:wm_ui/wm_ui.dart';

/// Dashboard repository that returns whatever the test gives it.
class FakeDashboardRepository implements DashboardRepository {
  FakeDashboardRepository(this._load);

  final Future<DashboardData> Function() _load;

  @override
  Future<DashboardData> load() => _load();
}

/// Stands in for the fingerprint / PIN prompt and answers at once.
class FakeAuthenticator implements DeviceAuthenticator {
  FakeAuthenticator(this.result);

  final DeviceAuthResult result;

  @override
  Future<DeviceAuthResult> authenticate({required String reason}) async =>
      result;
}

DashboardData sampleDashboard() => DashboardData(
      customer: const Customer(
        id: 'cus_test',
        firstName: 'Rudo',
        lastName: 'Moyo',
        maskedPhone: '+263 77 *** 4567',
      ),
      balance: const Money(minorUnits: 124050, currency: 'USD'),
      card: const CardInfo(
        id: 'card_test',
        name: 'Wiremit Visa',
        brand: 'Visa',
        last4: '4417',
        holderName: 'RUDO MOYO',
        expiryMonth: 8,
        expiryYear: 2029,
        status: CardStatus.active,
      ),
      recentActivity: [
        ActivityItem(
          id: 'act_test',
          counterparty: 'Tariro M.',
          amount: const Money(minorUnits: 10000, currency: 'USD'),
          status: ActivityStatus.pending,
          occurredAt: DateTime.now().subtract(const Duration(minutes: 12)),
        ),
      ],
      updatedAt: DateTime.now(),
    );

/// Shows one screen inside the real theme on a tall test window, with the
/// dashboard data faked. Extra [overrides] swap in other fakes.
Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  List<Override> overrides = const [],
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();

  tester.view.physicalSize = const Size(800, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      retry: (retryCount, error) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        dashboardRepositoryProvider.overrideWithValue(
          FakeDashboardRepository(() async => sampleDashboard()),
        ),
        ...overrides,
      ],
      child: MaterialApp(
        theme: WmTheme.light(),
        darkTheme: WmTheme.dark(),
        home: screen,
      ),
    ),
  );
  await settle(tester);
}

/// Moves the test clock forward in small steps so loading futures finish.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
}
