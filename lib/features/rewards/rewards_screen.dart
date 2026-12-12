import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/design/adaptive_page.dart';
import '../../core/design/adaptive_widgets.dart';
import '../../core/design/app_icons.dart';
import '../../core/design/motion.dart';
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
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              Icon(icons.points, color: brand.reward, size: 40),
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
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    subtitle: Text(
                      '${redemptions[i].reward.partner} · '
                      '${formatShortDate(redemptions[i].redeemedAt)}',
                    ),
                    trailing: SelectableText(
                      redemptions[i].code,
                      style: theme.textTheme.labelLarge?.mono,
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
    final icons = AppIcons.of(context);

    final icon = switch (reward.category) {
      RewardCategory.voucher => icons.voucher,
      RewardCategory.gear => icons.gear,
      RewardCategory.experience => icons.experience,
      RewardCategory.charity => icons.charity,
    };

    return AppCard(
      child: Row(
        children: [
          DecoratedBox(
            decoration: ShapeDecoration(
              shape: AppShapes.iconTile(context),
              color: scheme.surfaceContainerHighest,
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Icon(icon, size: 20, color: scheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(reward.title, style: theme.textTheme.titleSmallEmphasized),
                const SizedBox(height: 4),
                Text(
                  '${reward.partner} · ${formatNumber(reward.cost)} pts',
                  style: theme.textTheme.bodySmall?.tabular.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: affordable ? onRedeem : null,
            child: const Text('Redeem'),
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

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Reward unlocked',
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmallEmphasized,
        ),
        const SizedBox(height: 4),
        Text(
          'Show this code at ${redemption.reward.partner}',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        _Voucher(redemption: redemption),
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

/// the redeemed reward drawn like a paper voucher, the one rich object on
/// the sheet: gold stock, a perforated tear line and the code set in mono
class _Voucher extends StatelessWidget {
  const _Voucher({required this.redemption});

  final Redemption redemption;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = context.brand;
    final icons = AppIcons.of(context);
    final ink = brand.onRewardContainer;

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: brand.rewardContainer,
        shape: AppShapes.card(context),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Row(
              children: [
                Icon(icons.points, size: 18, color: brand.reward),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    redemption.reward.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmallEmphasized.copyWith(color: ink),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  redemption.reward.partner,
                  style: theme.textTheme.bodySmall?.copyWith(color: ink),
                ),
              ],
            ),
          ),
          CustomPaint(
            size: const Size.fromHeight(2),
            painter: _PerforationPainter(color: ink.withValues(alpha: 0.35)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Center(
              child: SelectableText(
                redemption.code,
                style: theme.textTheme.headlineMediumEmphasized.mono.copyWith(color: ink),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PerforationPainter extends CustomPainter {
  const _PerforationPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var x = 12.0; x < size.width - 8; x += 8) {
      canvas.drawCircle(Offset(x, size.height / 2), 1, paint);
    }
  }

  @override
  bool shouldRepaint(_PerforationPainter old) => old.color != color;
}
