import 'package:flutter/material.dart';

import '../../data/models/leaderboard_entry.dart';
import '../design/adaptive_widgets.dart';
import '../design/typography.dart';
import '../utils/formatters.dart';

/// ranked list of walkers, entries have to be sorted already (highest
/// first) and if the current user is outside the top rows their row gets
/// shown at the end. ranks are plain muted figures in one column, the only
/// accent is your own row
class LeaderboardList extends StatelessWidget {
  const LeaderboardList({super.key, required this.entries, this.maxRows = 10});

  final List<LeaderboardEntry> entries;
  final int maxRows;

  /// left padding + rank column + gap, so dividers start under the names
  static const double _textStart = 16 + 28 + 12;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const AppCard(child: Text('No one here yet, invite your team'));
    }
    final top = entries.take(maxRows).toList();
    final userIndex = entries.indexWhere((e) => e.isCurrentUser);
    final userOutsideTop = userIndex >= maxRows;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < top.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: _textStart),
            _Row(rank: i + 1, entry: top[i]),
          ],
          if (userOutsideTop) ...[
            const Divider(height: 1),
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
    final you = entry.isCurrentUser;
    final numbers = theme.textTheme.bodyMedium!.tabular;

    return Semantics(
      label: 'Rank $rank, ${entry.name}${you ? ', you' : ''}, '
          '${formatNumber(entry.steps)} steps',
      excludeSemantics: true,
      child: Container(
        color: you ? scheme.primary.withValues(alpha: 0.08) : null,
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            SizedBox(
              width: 28,
              child: Text(
                '$rank',
                textAlign: TextAlign.right,
                style: numbers.copyWith(color: you ? scheme.primary : scheme.onSurfaceVariant),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                you ? '${entry.name} (you)' : entry.name,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: you ? FontWeight.w500 : FontWeight.w400,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(formatNumber(entry.steps), style: numbers.copyWith(fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}
