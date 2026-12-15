import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'preferences.dart';

const _themeModeKey = 'theme_mode';
const _balanceHiddenKey = 'balance_hidden';

/// Light, dark or follow the system. Remembered between launches.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final saved = ref.read(sharedPreferencesProvider).getString(_themeModeKey);
    return ThemeMode.values.asNameMap()[saved] ?? ThemeMode.system;
  }

  Future<void> set(ThemeMode mode) async {
    state = mode;
    await ref.read(sharedPreferencesProvider).setString(_themeModeKey, mode.name);
  }
}

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

/// Whether the balance is hidden. Remembered between launches.
class BalanceHiddenNotifier extends Notifier<bool> {
  @override
  bool build() =>
      ref.read(sharedPreferencesProvider).getBool(_balanceHiddenKey) ?? false;

  Future<void> toggle() async {
    state = !state;
    await ref
        .read(sharedPreferencesProvider)
        .setBool(_balanceHiddenKey, state);
  }
}

final balanceHiddenProvider =
    NotifierProvider<BalanceHiddenNotifier, bool>(BalanceHiddenNotifier.new);