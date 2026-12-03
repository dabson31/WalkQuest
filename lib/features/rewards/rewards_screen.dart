import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/design/adaptive_page.dart';
import '../../core/design/adaptive_widgets.dart';
import '../../core/design/app_icons.dart';
import '../../core/design/motion.dart';
import '../../core/design/platform.dart';
import '../../core/design/shapes.dart';
import '../../core/design/typography.dart';
import '../../core/state/app_scope.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/brand_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/reward.dart';

/// "Rewards": spend points on partner rewards and see redeemed codes
class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  Future<void> _redeem(BuildContext context, AppState app, Reward reward) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Redeem ${reward.title}?',
      message: 'This uses ${formatNumber(reward.cost)} of your '
          '${formatNumber(app.user.pointsBalance)} points.',
      confirmLabel: 'Redeem',
    );
    if (!confirmed || !context.mounted) return;

    final redemption = app.redeem(reward);
    if (redemption == null) return;
    HapticFeedback.mediumImpact();

    await showAppSheet<void>(
      context,
      builder: (sheetContext) => _RedeemedSheet(redemption: redemption),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = Theme.of(context);
    final brand = context.brand;
    final icons = AppIcons.of(context);
    final redemptions = app.redemptions;

    return AppPage(
      title: 'Rewards',
      children: [
        // hero: the balance
        AppCard(
          tone: CardTone.hero,
          color: brand.rewardContainer,
          padding: const EdgeInsets.all(22),
          child: Row(
            children: [
              Icon(icons.points, color: brand.reward, size: 44),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SpringBuilder(
                      value: app.user.pointsBalance.toDouble(),
                      spring: (m) => m.slowEffects,
                      builder: (context, v, _) => Text(
                        formatNumber(v.round()),
                        style: theme.textTheme.displaySmallEmphasized.tabular
                            .copyWith(color: brand.onRewardContainer),
                      ),
                    ),
                    Text(
                      'points · 1 per ${app.pointsEngine.stepsPerPoint} steps, '
                      'plus daily goal bonuses',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: brand.onRewardContainer),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SectionHeader('Catalog'),
        for (final reward in app.rewards) ...[
          _RewardTile(
            reward: reward,
            affordable: app.canAfford(reward),
            onRedeem: () => _redeem(context, app, reward),
          ),
          const SizedBox(height: 12),
        ],
        Text(
          'Demo data: brand names are shown for illustration only. WalkQuest '
          'is not affiliated with or endorsed by these companies.',
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        if (redemptions.isNotEmpty) ...[
          const SectionHeader('My rewards'),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                for (var i = 0; i < redemptions.length; i++) ...[
                  if (i > 0) const Divider(height: 1, indent: 64),
                  ListTile(
                    leading: Icon(icons.ticket),
                    title: Text(
                      redemptions[i].reward.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${redemptions[i].reward.partner} · '
                      '${formatShortDate(redemptions[i].redeemedAt)}',
                    ),
                    trailing: SelectableText(
                      redemptions[i].code,
                      style: theme.textTheme.labelLargeEmphasized.tabular,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _RewardTile extends StatelessWidget {
  const _RewardTile({
    required this.reward,
    required this.affordable,
    required this.onRedeem,
  });

  final Reward reward;
  final bool affordable;
  final VoidCallback onRedeem;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brand = context.brand;
    final icons = AppIcons.of(context);
    final ios = context.isCupertino;

    final (IconData icon, Color tile, Color onTile) = switch (reward.category) {
      RewardCategory.voucher => (icons.voucher, scheme.primaryContainer, scheme.onPrimaryContainer),
      RewardCategory.gear => (icons.gear, scheme.secondaryContainer, scheme.onSecondaryContainer),
      RewardCategory.experience => (icons.experience, scheme.tertiaryContainer, scheme.onTertiaryContainer),
      RewardCategory.charity => (icons.charity, scheme.primaryContainer, scheme.onPrimaryContainer),
    };

    return AppCard(
      child: Row(
        children: [
          DecoratedBox(
            decoration: ShapeDecoration(
              shape: AppShapes.iconTile(context),
              color: ios ? scheme.primary : tile,
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Icon(icon, color: ios ? scheme.onPrimary : onTile),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(reward.title, style: theme.textTheme.titleSmallEmphasized),
                Text(
                  reward.partner,
                  style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 4),
                Text(
                  '${formatNumber(reward.cost)} pts',
                  style: theme.textTheme.labelLargeEmphasized.tabular
                      .copyWith(color: brand.onRewardContainer),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          affordable
              ? FilledButton(onPressed: onRedeem, child: const Text('Redeem'))
              : OutlinedButton(
                  onPressed: null,
                  child: Text('${formatNumber(reward.cost)} pts'),
                ),
        ],
      ),
    );
  }
}

class _RedeemedSheet extends StatelessWidget {
  const _RedeemedSheet({required this.redemption});

  final Redemption redemption;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final icons = AppIcons.of(context);
    final ios = context.isCupertino;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: SpringBuilder(
            value: 1,
            initialValue: 0.4,
            spring: (m) => m.defaultSpatial,
            builder: (context, s, child) => Transform.scale(scale: s, child: child),
            child: Container(
              width: 72,
              height: 72,
              decoration: ShapeDecoration(
                color: scheme.tertiaryContainer,
                shape: ios ? const CircleBorder() : AppShapes.softBurst,
              ),
              child: Icon(icons.success, size: 36, color: scheme.onTertiaryContainer),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Reward unlocked',
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmallEmphasized,
        ),
        const SizedBox(height: 6),
        Text(
          'Show this code at ${redemption.reward.partner}:',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        Center(
          child: SelectableText(
            redemption.code,
            style: theme.textTheme.headlineMediumEmphasized.copyWith(letterSpacing: 2),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: redemption.code));
                  HapticFeedback.lightImpact();
                },
                icon: Icon(icons.copy),
                label: const Text('Copy'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
