import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/debug_flags.dart';
import '../../core/settings.dart';
import '../dashboard/dashboard_providers.dart';

Future<void> showSettingsSheet(BuildContext context) {
  final c = context.wmColors;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: c.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(WmRadius.card)),
    ),
    builder: (_) => const _SettingsSheet(),
  );
}

class _SettingsSheet extends ConsumerWidget {
  const _SettingsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.wmColors;
    final mode = ref.watch(themeModeProvider);
    final flags = ref.watch(debugFlagsProvider);
    final flagsNotifier = ref.read(debugFlagsProvider.notifier);

    TextStyle heading() => WmTypography.heading.copyWith(color: c.textPrimary);
    TextStyle body() => WmTypography.body.copyWith(color: c.textPrimary);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          WmSpacing.screenPadding,
          0,
          WmSpacing.screenPadding,
          WmSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Settings',
              style: WmTypography.title.copyWith(color: c.textPrimary),
            ),
            const SizedBox(height: WmSpacing.lg),
            Text('Appearance', style: heading()),
            const SizedBox(height: WmSpacing.sm),
            WmSegmentedControl<ThemeMode>(
              segments: const [
                WmSegment(value: ThemeMode.system, label: 'System'),
                WmSegment(value: ThemeMode.light, label: 'Light'),
                WmSegment(value: ThemeMode.dark, label: 'Dark'),
              ],
              value: mode,
              onChanged: (value) =>
                  ref.read(themeModeProvider.notifier).set(value),
            ),
            const SizedBox(height: WmSpacing.xl),
            Text('Developer options', style: heading()),
            const SizedBox(height: WmSpacing.xs),
            Text(
              'For reviewers: show the failure states on demand.',
              style: WmTypography.caption.copyWith(color: c.textSecondary),
            ),
            const SizedBox(height: WmSpacing.sm),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Fail the next dashboard load', style: body()),
              value: flags.failDashboard,
              onChanged: flagsNotifier.setFailDashboard,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Fail liveness checks', style: body()),
              value: flags.failLiveness,
              onChanged: flagsNotifier.setFailLiveness,
            ),
            const SizedBox(height: WmSpacing.sm),
            WmButton(
              label: 'Reload dashboard',
              variant: WmButtonVariant.secondary,
              onPressed: () {
                Navigator.of(context).pop();
                ref.read(dashboardProvider.notifier).refresh();
              },
            ),
          ],
        ),
      ),
    );
  }
}