import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/design/adaptive_page.dart';
import '../../core/design/adaptive_widgets.dart';
import '../../core/design/app_icons.dart';
import '../../core/design/typography.dart';
import '../../core/state/app_scope.dart';
import '../../core/theme/brand_colors.dart';
import '../../core/utils/dates.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/leaderboard_list.dart';
import '../../core/widgets/progress_bar.dart';
import 'widgets/tournament_card.dart';

/// full view of one tournament: details, prizes, join button, standings
class TournamentDetailScreen extends StatelessWidget {
  const TournamentDetailScreen({super.key, required this.tournamentId});

  final String tournamentId;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final icons = AppIcons.of(context);
    final brand = context.brand;
    final t = app.tournamentById(tournamentId);
    final target = t.targetSteps;

    return AppPage(
      title: t.title,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SponsorChip(sponsor: t.sponsor),
              const SizedBox(height: 12),
              Text(t.description, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 16),
              Wrap(
                spacing: 16,
                runSpacing: 10,
                children: [
                  _Fact(
                    icon: icons.calendar,
                    text: '${formatShortDate(t.startDate)} – '
                        '${formatShortDate(addDays(t.endDate, -1))}',
                  ),
                  _Fact(icon: icons.timer, text: daysLeftLabel(daysLeft(t.endDate, app.today))),
                  _Fact(icon: icons.people, text: '${t.entrants} walkers'),
                  if (target != null)
                    _Fact(icon: icons.flag, text: 'Goal: ${formatNumber(target)} steps'),
                ],
              ),
            ],
          ),
        ),
        const SectionHeader('Prizes'),
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              for (var i = 0; i < t.prizes.length; i++) ...[
                if (i > 0) const Divider(height: 1, indent: 64),
                ListTile(
                  leading: Icon(icons.gift, color: brand.reward),
                  title: Text(
                    t.prizes[i].description,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(t.prizes[i].place),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (!t.joined)
          FilledButton.icon(
            onPressed: () {
              HapticFeedback.lightImpact();
              app.joinTournament(t);
              showToast(context, 'You joined ${t.title}. Good luck!');
            },
            icon: Icon(icons.add),
            label: const Text('Join for free'),
          )
        else if (target != null) ...[
          const SectionHeader('Your progress'),
          AppCard(
            tone: CardTone.hero,
            child: StepProgressBar(current: app.tournamentSteps(t), target: target),
          ),
        ],
        SectionHeader(target != null ? 'Top walkers' : 'Leaderboard'),
        LeaderboardList(entries: app.tournamentLeaderboard(t)),
        if (!t.joined)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Join to appear on the leaderboard.',
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Text(text, style: Theme.of(context).textTheme.bodyMedium?.tabular.copyWith(color: color)),
      ],
    );
  }
}
