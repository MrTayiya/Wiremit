import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wiremit/app.dart';
import 'package:wiremit/core/preferences.dart';
import 'package:wiremit/data/repositories.dart';
import 'package:wiremit/domain/dashboard_repository.dart';
import 'package:wiremit/domain/models.dart';

class _FakeRepository implements DashboardRepository {
  _FakeRepository(this._load);

  final Future<DashboardData> Function() _load;

  @override
  Future<DashboardData> load() => _load();
}

DashboardData _sample() => DashboardData(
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

Future<SharedPreferences> _pumpApp(
  WidgetTester tester,
  DashboardRepository repository,
) async {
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
        dashboardRepositoryProvider.overrideWithValue(repository),
      ],
      child: const WiremitApp(),
    ),
  );
  await tester.pumpAndSettle();
  return prefs;
}

void main() {
  testWidgets('shows balance, card and recent activity once loaded',
      (tester) async {
    await _pumpApp(tester, _FakeRepository(() async => _sample()));

    expect(find.text('USD 1,240.50'), findsOneWidget);
    expect(find.text('Wiremit Visa'), findsOneWidget);
    expect(find.text('•••• 4417'), findsOneWidget);
    expect(find.text('Not in wallet'), findsOneWidget);
    expect(find.text('Tariro M.'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('Verify your identity to unlock your card'),
        findsOneWidget);
  });

  testWidgets('hiding the balance masks it and is remembered', (tester) async {
    final prefs = await _pumpApp(tester, _FakeRepository(() async => _sample()));

    await tester.tap(find.byTooltip('Hide balance'));
    await tester.pumpAndSettle();

    expect(find.text('USD ••••••'), findsOneWidget);
    expect(find.text('USD 1,240.50'), findsNothing);
    expect(prefs.getBool('balance_hidden'), isTrue);
  });

  testWidgets('shows the error state and recovers when Retry is tapped',
      (tester) async {
    var calls = 0;
    final repository = _FakeRepository(() async {
      calls++;
      if (calls == 1) throw const DashboardLoadException('boom');
      return _sample();
    });

    await _pumpApp(tester, repository);

    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('Wiremit Visa'), findsNothing);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Something went wrong'), findsNothing);
    expect(find.text('Wiremit Visa'), findsOneWidget);
  });
}