import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories.dart';
import '../../domain/models.dart';

class DashboardNotifier extends AsyncNotifier<DashboardData> {
  @override
  Future<DashboardData> build() {
    return ref.read(dashboardRepositoryProvider).load();
  }

  Future<void> refresh() async {
    final previousData = state.value;

    if (previousData != null) {
      // Keep the existing dashboard data visible during refresh.
      state = AsyncData(previousData);
    } else {
      state = const AsyncLoading<DashboardData>();
    }

    final result = await AsyncValue.guard(
      () => ref.read(dashboardRepositoryProvider).load(),
    );

    state = result;
  }
}

final dashboardProvider =
    AsyncNotifierProvider<DashboardNotifier, DashboardData>(
  DashboardNotifier.new,
);

class IdentityStatusNotifier extends Notifier<IdentityStatus> {
  @override
  IdentityStatus build() => IdentityStatus.notStarted;

  void set(IdentityStatus status) => state = status;
}

final identityStatusProvider =
    NotifierProvider<IdentityStatusNotifier, IdentityStatus>(
  IdentityStatusNotifier.new,
);

class WalletStatusNotifier extends Notifier<WalletStatus> {
  @override
  WalletStatus build() => WalletStatus.notAdded;

  void set(WalletStatus status) => state = status;
}

final walletStatusProvider =
    NotifierProvider<WalletStatusNotifier, WalletStatus>(
  WalletStatusNotifier.new,
);