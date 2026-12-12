import 'package:flutter/material.dart';

import '../../../core/design/adaptive_widgets.dart';
import '../../../core/design/app_icons.dart';
import '../../../core/design/typography.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../data/models/tournament.dart';
import '../tournament_detail_screen.dart';

/// summary card for a tournament, tapping opens the detail screen. the
/// monthly cup is the hero (more room, a big rank number in the accent) and
/// sponsored challenges use a quieter outlined card
class TournamentCard extends StatelessWidget {
  const TournamentCard({super.key, required this.tournament, this.hero = false});

  final Tournament tournament;
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final icons = AppIcons.of(context);
    final t = tournament;
    final left = daysLeft(t.endDate, app.today);
    final target = t.targetSteps;
    final fg = scheme.onSurface;
    final fgMuted = scheme.onSurfaceVariant;

    return AppCard(
      tone: hero ? CardTone.hero : CardTone.outlined,
      padding: EdgeInsets.all(hero ? 20 : 16),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => TournamentDetailScreen(tournamentId: t.id)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: SponsorChip(sponsor: t.sponsor)),
              const SizedBox(width: 8),
              Icon(icons.timer, size: 16, color: fgMuted),
              const SizedBox(width: 4),
              Text(daysLeftLabel(left), style: theme.textTheme.bodySmall?.copyWith(color: fgMuted)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            t.title,
            style: (hero
                    ? theme.textTheme.headlineSmallEmphasized
                    : theme.textTheme.titleMediumEmphasized)
                .copyWith(color: fg),
          ),
          const SizedBox(height: 4),
          Text(
            t.prizes.isEmpty
                ? '${t.entrants} walkers'
                : '${t.entrants} walkers · ${t.prizes.first.description}',
            style: theme.textTheme.bodySmall?.copyWith(color: fgMuted),
          ),
          const SizedBox(height: 16),
          if (!t.joined)
            Text(
              'Free to join',
              style: theme.textTheme.labelLargeEmphasized.copyWith(color: scheme.primary),
            )
          else if (target != null)
            StepProgressBar(current: app.tournamentSteps(t), target: target)
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '#${app.tournamentRank(t)}',
                  style: theme.textTheme.displaySmallEmphasized.tabular.copyWith(color: scheme.primary),
                ),
                const SizedBox(width: 12),
                // takes whatever space the rank number leaves and wraps
                // to a second line instead of overflowing on small phones
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      'your rank · ${formatNumber(app.tournamentSteps(t))} steps',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(color: fgMuted),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// the "Sponsored by …" line, quiet muted text, no pill
class SponsorChip extends StatelessWidget {
  const SponsorChip({super.key, required this.sponsor});

  final String sponsor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      'Sponsored by $sponsor',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
    );
  }
}
