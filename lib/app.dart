import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

import 'core/settings.dart';
import 'features/dashboard/dashboard_screen.dart';

class WiremitApp extends ConsumerWidget {
  const WiremitApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Wiremit',
      debugShowCheckedModeBanner: false,
      theme: WmTheme.light(),
      darkTheme: WmTheme.dark(),
      themeMode: ref.watch(themeModeProvider),
      home: const DashboardScreen(),
    );
  }
}