import 'package:flutter/material.dart';

import '../../data/models/leaderboard_entry.dart';
import '../design/adaptive_widgets.dart';
import '../design/platform.dart';
import '../design/shapes.dart';
import '../design/typography.dart';
import '../theme/brand_colors.dart';
import '../utils/formatters.dart';

/// ranked list of walkers, entries have to be sorted already (highest
/// first) and if the current user is outside the top rows their row gets
/// shown at the end. top 3 get expressive badge shapes on Android (burst,
/// cookie, pentagon), angular forms that contrast with the rounded card,
/// iOS just keeps circles
class LeaderboardList extends StatelessWidget {
  const LeaderboardList({super.key, required this.entries, this.maxRows = 10});

  final List<LeaderboardEntry> entries;
  final int maxRows;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const AppCard(child: Text('No one here yet — invite your team!'));
    }

    final top = entries.take(maxRows).toList();
    final userIndex = entries.indexWhere((e) => e.isCurrentUser);
    final userOutsideTop = userIndex >= maxRows;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < top.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 60),
            _Row(rank: i + 1, entry: top[i]),
          ],
          if (userOutsideTop) ...[
            const Divider(height: 1, thickness: 2),
            _Row(rank: userIndex + 1, entry: entries[userIndex]),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.rank, required this.entry});

  final int rank;
  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final highlight = entry.isCurrentUser;

    return Semantics(
      label: 'Rank $rank, ${entry.name}${highlight ? ', you' : ''}, '
          '${formatNumber(entry.steps)} steps',
      excludeSemantics: true,
      child: Container(
        color: highlight ? scheme.primaryContainer.withValues(alpha: 0.55) : null,
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            _RankBadge(rank: rank),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                highlight ? '${entry.name} (You)' : entry.name,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              formatNumber(entry.steps),
              style: theme.textTheme.titleSmallEmphasized.tabular,
            ),
            const SizedBox(width: 4),
            Text(
              'steps',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _RankBadge extends StatelessWidget {
  const _RankBadge({required this.rank});

  final int rank;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brand = context.brand;
    final ios = context.isCupertino;

    final (ShapeBorder shape, Color fill, Color fg) = switch (rank) {
      1 => (ios ? const CircleBorder() : AppShapes.softBurst, brand.rewardContainer, brand.onRewardContainer),
      2 => (ios ? const CircleBorder() : AppShapes.cookie, scheme.tertiaryContainer, scheme.onTertiaryContainer),
      3 => (ios ? const CircleBorder() : AppShapes.pentagon, scheme.secondaryContainer, scheme.onSecondaryContainer),
      _ => (const CircleBorder(), scheme.surfaceContainerHighest, scheme.onSurfaceVariant),
    };

    return SizedBox.square(
      dimension: 32,
      child: DecoratedBox(
        decoration: ShapeDecoration(shape: shape, color: fill),
        child: Center(
          child: Text(
            '$rank',
            style: theme.textTheme.labelLargeEmphasized.tabular.copyWith(color: fg),
          ),
        ),
      ),
    );
  }
}
