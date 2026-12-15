import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

void main() => runApp(const PreviewApp());

/// Temporary preview of the wm_ui components. Replaced by the real app shell
/// and the component gallery in later steps.
class PreviewApp extends StatefulWidget {
  const PreviewApp({super.key});

  @override
  State<PreviewApp> createState() => _PreviewAppState();
}

class _PreviewAppState extends State<PreviewApp> {
  ThemeMode _mode = ThemeMode.system;

  void _cycleTheme() => setState(() {
        _mode = switch (_mode) {
          ThemeMode.system => ThemeMode.light,
          ThemeMode.light => ThemeMode.dark,
          ThemeMode.dark => ThemeMode.system,
        };
      });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wiremit',
      theme: WmTheme.light(),
      darkTheme: WmTheme.dark(),
      themeMode: _mode,
      home: PreviewScreen(mode: _mode, onCycleTheme: _cycleTheme),
    );
  }
}

class PreviewScreen extends StatefulWidget {
  const PreviewScreen({
    super.key,
    required this.mode,
    required this.onCycleTheme,
  });

  final ThemeMode mode;
  final VoidCallback onCycleTheme;

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  String _document = 'passport';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Component preview'),
        actions: [
          IconButton(
            onPressed: widget.onCycleTheme,
            tooltip: 'Theme: ${widget.mode.name}',
            icon: const Icon(Icons.brightness_6_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(WmSpacing.screenPadding),
        children: [
          _Section('Buttons', [
            WmButton(label: 'Add to wallet', onPressed: () {}),
            const SizedBox(height: WmSpacing.sm),
            const WmButton(label: 'Disabled', onPressed: null),
            const SizedBox(height: WmSpacing.sm),
            WmButton(label: 'Loading', isLoading: true, onPressed: () {}),
            const SizedBox(height: WmSpacing.sm),
            WmButton(
              label: 'Secondary',
              variant: WmButtonVariant.secondary,
              onPressed: () {},
            ),
            const SizedBox(height: WmSpacing.sm),
            WmButton(
              label: 'Text button',
              variant: WmButtonVariant.text,
              onPressed: () {},
            ),
          ]),
          const _Section('Status chips', [
            Wrap(
              spacing: WmSpacing.sm,
              runSpacing: WmSpacing.sm,
              children: [
                WmStatusChip(label: 'Pending', tone: WmChipTone.warning),
                WmStatusChip(label: 'Paid', tone: WmChipTone.success),
                WmStatusChip(label: 'Active', tone: WmChipTone.success),
                WmStatusChip(label: 'Failed', tone: WmChipTone.error),
                WmStatusChip(label: 'Cancelled', tone: WmChipTone.neutral),
                WmStatusChip(label: 'Not in wallet', tone: WmChipTone.neutral),
              ],
            ),
          ]),
          const _Section('Amount display', [
            WmAmountDisplay(currency: 'USD', formattedValue: '1,240.50'),
            SizedBox(height: WmSpacing.sm),
            WmAmountDisplay(
              currency: 'USD',
              formattedValue: '1,240.50',
              hidden: true,
            ),
          ]),
          const _Section('List row', [
            WmListRow(
              leading: WmAvatar(initials: 'TM'),
              title: 'Tariro M.',
              subtitle: 'Today, 08:12',
              trailing: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  WmAmountDisplay(
                    currency: 'USD',
                    formattedValue: '100.00',
                    compact: true,
                  ),
                  SizedBox(height: WmSpacing.xs),
                  WmStatusChip(label: 'Pending', tone: WmChipTone.warning),
                ],
              ),
            ),
          ]),
          _Section('Card tile', [
            WmCardTile(
              title: 'Wiremit Visa',
              last4: '4417',
              status: const WmStatusChip(
                label: 'Not in wallet',
                tone: WmChipTone.neutral,
              ),
              onTap: () {},
            ),
          ]),
          _Section('Segmented control', [
            WmSegmentedControl<String>(
              segments: const [
                WmSegment(value: 'passport', label: 'Passport'),
                WmSegment(value: 'id', label: 'National ID'),
                WmSegment(value: 'licence', label: 'Licence'),
              ],
              value: _document,
              onChanged: (value) => setState(() => _document = value),
            ),
          ]),
          const _Section('Step indicator', [
            WmStepIndicator(current: 2, total: 3, label: 'Liveness'),
          ]),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.children);

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: WmSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: WmSpacing.md),
          ...children,
        ],
      ),
    );
  }
}