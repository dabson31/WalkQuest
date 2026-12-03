import 'package:flutter/material.dart';

import '../../../core/design/adaptive_widgets.dart';
import '../../../core/design/app_icons.dart';
import '../../../core/design/platform.dart';
import '../../../core/design/typography.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/brand_colors.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../data/models/tournament.dart';
import '../tournament_detail_screen.dart';

/// summary card for a tournament, tapping opens the detail screen. the
/// monthly cup is the hero (rich color on Android, big rank number) and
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
    // on Android the hero card is tertiaryContainer, so text uses its on-color
    final onHero = hero && !context.isCupertino;
    final fg = onHero ? scheme.onTertiaryContainer : scheme.onSurface;
    final fgMuted = onHero ? scheme.onTertiaryContainer : scheme.onSurfaceVariant;

    return AppCard(
      tone: hero ? CardTone.hero : CardTone.outlined,
      color: onHero ? scheme.tertiaryContainer : null,
      padding: const EdgeInsets.all(18),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => TournamentDetailScreen(tournamentId: t.id)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(child: SponsorChip(sponsor: t.sponsor)),
              const SizedBox(width: 8),
              const Spacer(),
              Icon(icons.timer, size: 16, color: fgMuted),
              const SizedBox(width: 4),
              Text(daysLeftLabel(left), style: theme.textTheme.bodySmall?.copyWith(color: fgMuted)),
            ],
          ),
          const SizedBox(height: 14),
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
          const SizedBox(height: 14),
          if (!t.joined)
            Text(
              'Free to join',
              style: theme.textTheme.labelLargeEmphasized.copyWith(
                color: onHero ? fg : scheme.primary,
              ),
            )
          else if (target != null)
            StepProgressBar(current: app.tournamentSteps(t), target: target)
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '#${app.tournamentRank(t)}',
                  style: theme.textTheme.displaySmallEmphasized.tabular.copyWith(color: fg),
                ),
                const SizedBox(width: 10),
                // takes whatever space the rank number leaves and wraps
                // to a second line instead of overflowing on small phones
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 6),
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

/// pill-shaped "Sponsored by …" label
class SponsorChip extends StatelessWidget {
  const SponsorChip({super.key, required this.sponsor});

  final String sponsor;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: ShapeDecoration(
        color: brand.rewardContainer,
        shape: const StadiumBorder(),
      ),
      child: Text(
        'Sponsored by $sponsor',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: brand.onRewardContainer,
            ),
      ),
    );
  }
}
