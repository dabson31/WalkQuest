import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/design/adaptive_page.dart';
import '../../core/design/adaptive_widgets.dart';
import '../../core/design/app_icons.dart';
import '../../core/design/typography.dart';
import '../../core/state/app_scope.dart';
import '../../core/theme/brand_colors.dart';
import '../../core/utils/dates.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/points_badge.dart';
import '../../core/widgets/stat_tile.dart';
import '../../services/points/activity_stats.dart';
import '../profile/profile_screen.dart';
import '../tournaments/tournament_detail_screen.dart';
import 'widgets/step_ring.dart';
import 'widgets/tracking_status.dart';
import 'widgets/weekly_chart.dart';

/// "Today": steps vs goal (hero), streak, points, week chart, monthly rank
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brand = context.brand;
    final icons = AppIcons.of(context);
    final steps = app.todaySteps;
    final monthly = app.monthlyTournament;

    return AppPage(
      title: 'Hi, ${app.user.name}',
      subtitle: formatLongDate(app.today),
      actions: [
        PointsBadge(points: app.user.pointsBalance),
        const SizedBox(width: 4),
        IconButton(
          tooltip: 'Profile',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const ProfileScreen()),
          ),
          icon: CircleAvatar(
            radius: 16,
            backgroundColor: scheme.tertiaryContainer,
            child: Text(
              initials(app.user.name),
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onTertiaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
      children: [
        // hero card: the one thing this screen is about
        AppCard(
          tone: CardTone.hero,
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          child: Column(
            children: [
              StepRing(steps: steps, goal: app.user.dailyGoal),
              const SizedBox(height: 20),
              // three equal columns so big numbers or a narrow phone
              // can't push the row off the card
              Row(
                children: [
                  Expanded(
                    child: _MiniStat(
                      label: 'Distance',
                      value: formatKm(ActivityStats.distanceMeters(steps)),
                    ),
                  ),
                  Expanded(
                    child: _MiniStat(
                      label: 'Calories',
                      value: '${ActivityStats.calories(steps)} kcal',
                    ),
                  ),
                  Expanded(
                    child: _MiniStat(label: 'Points today', value: '+${app.todayPoints}'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (app.usesSimulatedSteps) ...[
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: app.toggleWalk,
                        icon: Icon(app.isWalking ? icons.stop : icons.play),
                        label: Text(app.isWalking ? 'Stop walk' : 'Start walk'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: () => app.addSteps(1000),
                      child: const Text('+1,000'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Demo mode: steps are simulated.',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ] else ...[
                TrackingStatusBanner(
                  status: app.trackingStatus,
                  onRetry: app.retryTracking,
                ),
                // handy when presenting on an emulator with no sensor
                if (kDebugMode)
                  TextButton(
                    onPressed: () => app.addSteps(1000),
                    child: const Text('+1,000 test steps (debug only)'),
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: StatTile(
                icon: icons.streak,
                value: '${app.currentStreak}',
                label: 'Day streak',
                color: brand.streak,
                containerColor: scheme.tertiaryContainer,
                onContainerColor: scheme.onTertiaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatTile(
                icon: icons.points,
                value: formatNumber(app.user.pointsBalance),
                label: 'Points to spend',
                color: brand.reward,
                containerColor: brand.rewardContainer,
                onContainerColor: brand.onRewardContainer,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        WeeklyChart(days: app.lastDays(7), goal: app.user.dailyGoal),
        if (monthly != null) ...[
          const SectionHeader('This month'),
          AppCard(
            tone: CardTone.outlined,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => TournamentDetailScreen(tournamentId: monthly.id),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: ShapeDecoration(
                    color: scheme.secondaryContainer,
                    shape: const CircleBorder(),
                  ),
                  child: Text(
                    monthly.joined ? '#${app.tournamentRank(monthly)}' : '—',
                    style: theme.textTheme.titleMediumEmphasized.tabular.copyWith(
                      color: scheme.onSecondaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(monthly.title, style: theme.textTheme.titleMediumEmphasized),
                      Text(
                        monthly.joined
                            ? 'of ${monthly.entrants} walkers · '
                                '${daysLeftLabel(daysLeft(monthly.endDate, app.today))}'
                            : 'Join free and win prizes',
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                Icon(icons.chevron, color: scheme.onSurfaceVariant),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        // shrinks the number a bit instead of overflowing when it's long
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value, maxLines: 1, style: theme.textTheme.titleMediumEmphasized.tabular),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
