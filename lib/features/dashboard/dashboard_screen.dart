import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/formatters.dart';
import '../../core/platform.dart';
import '../../core/settings.dart';
import '../../domain/models.dart';
import '../settings/settings_sheet.dart';
import 'dashboard_providers.dart';

/// Home screen. It only shows state and reports taps through callbacks; the
/// app shell decides where those taps lead. A callback left null hides the
/// control that would use it.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({
    super.key,
    this.onOpenCard,
    this.onStartVerification,
    this.onSeeAllActivity,
  });

  final VoidCallback? onOpenCard;
  final VoidCallback? onStartVerification;
  final VoidCallback? onSeeAllActivity;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.wmColors;
    final dashboard = ref.watch(dashboardProvider);
    final notifier = ref.read(dashboardProvider.notifier);

    final Widget body;
    if (dashboard.hasValue) {
      body = _Content(
        data: dashboard.requireValue,
        onOpenCard: onOpenCard,
        onStartVerification: onStartVerification,
        onSeeAllActivity: onSeeAllActivity,
      );
    } else if (dashboard.hasError) {
      body = WmStateView(
        icon: Icons.cloud_off_outlined,
        title: 'Something went wrong',
        message:
            'We could not load your dashboard. Check your connection and try again.',
        actionLabel: 'Retry',
        onAction: notifier.refresh,
      );
    } else {
      body = const _DashboardSkeleton();
    }

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: c.primary,
          backgroundColor: c.surface,
          onRefresh: notifier.refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              WmSpacing.screenPadding,
              WmSpacing.sm,
              WmSpacing.screenPadding,
              WmSpacing.xxl,
            ),
            children: [
              _Header(customer: dashboard.value?.customer),
              const SizedBox(height: WmSpacing.lg),
              body,
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({this.customer});

  final Customer? customer;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final customer = this.customer;

    return Row(
      children: [
        if (customer != null) ...[
          WmAvatar(initials: customer.initials),
          const SizedBox(width: WmSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greetingFor(DateTime.now()),
                  style: WmTypography.caption.copyWith(color: c.textSecondary),
                ),
                Text(
                  customer.firstName,
                  style: WmTypography.heading.copyWith(color: c.textPrimary),
                ),
              ],
            ),
          ),
        ] else
          Expanded(
            child: Text(
              'Wiremit',
              style: WmTypography.title.copyWith(color: c.textPrimary),
            ),
          ),
        IconButton(
          tooltip: 'Settings',
          color: c.textPrimary,
          icon: const Icon(Icons.settings_outlined, size: WmSizes.icon),
          onPressed: () => showSettingsSheet(context),
        ),
      ],
    );
  }
}

class _Content extends ConsumerWidget {
  const _Content({
    required this.data,
    this.onOpenCard,
    this.onStartVerification,
    this.onSeeAllActivity,
  });

  final DashboardData data;
  final VoidCallback? onOpenCard;
  final VoidCallback? onStartVerification;
  final VoidCallback? onSeeAllActivity;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.wmColors;
    final identity = ref.watch(identityStatusProvider);
    final wallet = ref.watch(walletStatusProvider);
    final walletName = walletNameFor(Theme.of(context).platform);
    final inWallet = wallet == WalletStatus.added;
    final now = DateTime.now();
    final activity = data.recentActivity;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _BalanceCard(balance: data.balance, updatedAt: data.updatedAt),
        const SizedBox(height: WmSpacing.lg),
        _IdentityBanner(status: identity, onStart: onStartVerification),
        const SizedBox(height: WmSpacing.xl),
        _SectionHeader(
          title: 'Your card',
          actionLabel: 'Manage',
          onAction: onOpenCard,
        ),
        const SizedBox(height: WmSpacing.sm),
        WmCardTile(
          title: data.card.name,
          last4: data.card.last4,
          status: WmStatusChip(
            label: inWallet ? 'In $walletName' : 'Not in wallet',
            tone: inWallet ? WmChipTone.success : WmChipTone.neutral,
          ),
          onTap: onOpenCard,
        ),
        const SizedBox(height: WmSpacing.xl),
        _SectionHeader(
          title: 'Recent activity',
          actionLabel: 'See all',
          onAction: onSeeAllActivity,
        ),
        const SizedBox(height: WmSpacing.xs),
        if (activity.isEmpty)
          const WmStateView(
            icon: Icons.receipt_long_outlined,
            title: 'No activity yet',
            message: 'Money you send or receive will show up here.',
          )
        else
          for (var i = 0; i < activity.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                color: c.border.withValues(alpha: 0.4),
              ),
            _ActivityRow(item: activity[i], now: now),
          ],
      ],
    );
  }
}

class _BalanceCard extends ConsumerWidget {
  const _BalanceCard({required this.balance, required this.updatedAt});

  final Money balance;
  final DateTime updatedAt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.wmColors;
    final hidden = ref.watch(balanceHiddenProvider);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(WmRadius.card),
        border: Border.all(color: c.border.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(WmSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Available balance',
                    style:
                        WmTypography.caption.copyWith(color: c.textSecondary),
                  ),
                ),
                IconButton(
                  tooltip: hidden ? 'Show balance' : 'Hide balance',
                  color: c.textPrimary,
                  icon: Icon(
                    hidden
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: WmSizes.icon,
                  ),
                  onPressed: () =>
                      ref.read(balanceHiddenProvider.notifier).toggle(),
                ),
              ],
            ),
            WmAmountDisplay(
              currency: balance.currency,
              formattedValue: formatAmount(balance.minorUnits),
              hidden: hidden,
            ),
            const SizedBox(height: WmSpacing.sm),
            Text(
              formatUpdated(updatedAt, DateTime.now()),
              style: WmTypography.caption.copyWith(color: c.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _IdentityBanner extends StatelessWidget {
  const _IdentityBanner({required this.status, this.onStart});

  final IdentityStatus status;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      IdentityStatus.notStarted => WmBanner(
          icon: Icons.verified_user_outlined,
          message: 'Verify your identity to unlock your card',
          actionLabel: 'Start',
          onAction: onStart,
        ),
      IdentityStatus.inReview => const WmBanner(
          icon: Icons.hourglass_empty_outlined,
          tone: WmBannerTone.warning,
          message:
              'Your identity is in review. We will let you know when it is done.',
        ),
      IdentityStatus.verified => const WmBanner(
          icon: Icons.check_circle_outline,
          tone: WmBannerTone.success,
          message: 'Your identity is verified.',
        ),
    };
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    this.onAction,
  });

  final String title;
  final String actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: WmSizes.minTouchTarget),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: WmTypography.heading.copyWith(color: c.textPrimary),
            ),
          ),
          if (onAction != null)
            WmButton(
              label: actionLabel,
              onPressed: onAction,
              variant: WmButtonVariant.text,
              expand: false,
            ),
        ],
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.item, required this.now});

  final ActivityItem item;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final (label, tone) = switch (item.status) {
      ActivityStatus.pending => ('Pending', WmChipTone.warning),
      ActivityStatus.paid => ('Paid', WmChipTone.success),
      ActivityStatus.failed => ('Failed', WmChipTone.error),
      ActivityStatus.cancelled => ('Cancelled', WmChipTone.neutral),
    };
    final amount = formatAmount(item.amount.minorUnits);
    final time = formatActivityTime(item.occurredAt, now);

    return WmListRow(
      leading: WmAvatar(initials: item.initials),
      title: item.counterparty,
      subtitle: time,
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          WmAmountDisplay(
            currency: item.amount.currency,
            formattedValue: amount,
            compact: true,
          ),
          const SizedBox(height: WmSpacing.xs),
          WmStatusChip(label: label, tone: tone),
        ],
      ),
      semanticLabel:
          '${item.counterparty}, $amount ${item.amount.currency}, $label, $time',
    );
  }
}

/// Same shape as the real content, so nothing jumps when the data arrives.
class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading your dashboard',
      liveRegion: true,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WmSkeleton(width: double.infinity, height: 132, radius: WmRadius.card),
          SizedBox(height: WmSpacing.lg),
          WmSkeleton(width: double.infinity, height: 88, radius: WmRadius.card),
          SizedBox(height: WmSpacing.xl),
          WmSkeleton(width: 96, height: 18),
          SizedBox(height: WmSpacing.md),
          WmSkeleton(width: double.infinity, height: 68, radius: WmRadius.card),
          SizedBox(height: WmSpacing.xl),
          WmSkeleton(width: 140, height: 18),
          SizedBox(height: WmSpacing.md),
          _SkeletonRow(),
          _SkeletonRow(),
          _SkeletonRow(),
        ],
      ),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: WmSpacing.md),
      child: Row(
        children: [
          WmSkeleton(width: 40, height: 40, circle: true),
          SizedBox(width: WmSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                WmSkeleton(width: 120, height: 14),
                SizedBox(height: WmSpacing.sm),
                WmSkeleton(width: 80, height: 12),
              ],
            ),
          ),
          WmSkeleton(width: 64, height: 14),
        ],
      ),
    );
  }
}