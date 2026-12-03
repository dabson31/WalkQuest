import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/design/adaptive_page.dart';
import '../../core/design/adaptive_widgets.dart';
import '../../core/design/app_icons.dart';
import '../../core/design/motion.dart';
import '../../core/design/platform.dart';
import '../../core/design/progress.dart';
import '../../core/design/typography.dart';
import '../../core/state/app_scope.dart';
import '../../core/theme/brand_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/stat_tile.dart';
import '../../data/models/league.dart';
import '../../services/insights/league_insights.dart';
import 'widgets/add_challenge_dialog.dart';

/// what the company (league admin / HR) actually pays for, is the team
/// walking more or not. participation, trend, engagement and a suggested
/// action
class CompanyDashboardScreen extends StatelessWidget {
  const CompanyDashboardScreen({super.key, required this.leagueId});

  final String leagueId;

  void _copyReport(BuildContext context, League league, LeagueInsights insights) {
    Clipboard.setData(ClipboardData(
      text: insights.weeklyReport(
        leagueName: league.name,
        organization: league.organization,
      ),
    ));
    HapticFeedback.lightImpact();
    showToast(context, 'Weekly report copied. Paste it into an email or chat.');
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brand = context.brand;
    final icons = AppIcons.of(context);
    final league = app.leagueById(leagueId);
    final insights = app.leagueInsights(league);
    final seats = insights.seatLimit;

    return AppPage(
      title: 'Company dashboard',
      subtitle: '${league.organization} · last 7 days',
      actions: [
        IconButton(
          tooltip: 'Copy weekly report',
          onPressed: () => _copyReport(context, league, insights),
          icon: Icon(icons.copy),
        ),
      ],
      children: [
        _ParticipationHero(insights: insights),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: StatTile(
                icon: icons.walk,
                value: _compact(insights.teamStepsThisWeek),
                label: 'Team steps',
                color: scheme.primary,
                containerColor: scheme.primaryContainer,
                onContainerColor: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatTile(
                icon: icons.chart,
                value: formatNumber(insights.avgDailyStepsPerMember),
                label: 'Avg steps / person / day',
                color: scheme.tertiary,
                containerColor: scheme.tertiaryContainer,
                onContainerColor: scheme.onTertiaryContainer,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: StatTile(
                icon: icons.trendUp,
                value: insights.mostImproved == null
                    ? '—'
                    : '+${_compact(insights.mostImprovedGain)}',
                label: insights.mostImproved == null
                    ? 'Most improved'
                    : 'Most improved: ${insights.mostImproved!.name}',
                color: brand.streak,
                containerColor: brand.rewardContainer,
                onContainerColor: brand.onRewardContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatTile(
                icon: icons.people,
                value: seats == null
                    ? '${insights.memberCount}'
                    : '${insights.memberCount}/$seats',
                label: seats == null ? 'Members' : 'Seats used',
                color: scheme.secondary,
                containerColor: scheme.secondaryContainer,
                onContainerColor: scheme.onSecondaryContainer,
              ),
            ),
          ],
        ),
        const SectionHeader('Team steps per week'),
        _TrendChart(weeks: insights.weeklyTeamSteps),
        const SectionHeader('Engagement'),
        _EngagementCard(insights: insights),
        if (insights.memberCount <= 1 || insights.inactiveMembers > 0) ...[
          const SectionHeader('Suggested action'),
          _SuggestionCard(league: league, insights: insights),
        ],
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () => _copyReport(context, league, insights),
          icon: Icon(icons.copy),
          label: const Text('Copy weekly report'),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icons.lock, size: 16, color: scheme.onSurfaceVariant),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Privacy: the company sees team-level numbers. Individual names '
                'appear only for positive recognition and on the opt-in leaderboard.',
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// 296,040 → "296K", 1,250,000 → "1.3M", 950 → "950"
  static String _compact(int value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (value >= 10000) return '${(value / 1000).round()}K';
    return formatNumber(value);
  }
}

// -----------------------------------------------------------------------------

class _ParticipationHero extends StatelessWidget {
  const _ParticipationHero({required this.insights});

  final LeagueInsights insights;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final icons = AppIcons.of(context);
    final ios = context.isCupertino;
    final fg = ios ? scheme.onSurface : scheme.onPrimaryContainer;
    final change = insights.weekOverWeekChange;
    final up = (change ?? 0) >= 0;
    final percent = (insights.participationRate * 100).round();

    return Semantics(
      label: 'Participation $percent percent. ${insights.activeMembers} of '
          '${insights.memberCount} members walked this week.',
      child: AppCard(
        tone: CardTone.hero,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Participation', style: theme.textTheme.titleSmallEmphasized.copyWith(color: fg)),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SpringBuilder(
                  value: percent.toDouble(),
                  initialValue: 0,
                  spring: (m) => m.slowEffects,
                  builder: (context, v, _) => Text(
                    '${v.round()}%',
                    style: theme.textTheme.displayMediumEmphasized.tabular.copyWith(color: fg),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      '${insights.activeMembers} of ${insights.memberCount} '
                      'members walked this week',
                      style: theme.textTheme.bodyMedium?.copyWith(color: fg),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AppProgressBar(value: insights.participationRate),
            if (change != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: ShapeDecoration(
                  shape: const StadiumBorder(),
                  color: up ? scheme.secondaryContainer : scheme.errorContainer,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      up ? icons.trendUp : icons.trendDown,
                      size: 16,
                      color: up ? scheme.onSecondaryContainer : scheme.onErrorContainer,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${up ? '+' : ''}${(change * 100).round()}% team steps vs last week',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: up ? scheme.onSecondaryContainer : scheme.onErrorContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------

class _TrendChart extends StatelessWidget {
  const _TrendChart({required this.weeks});

  /// oldest first; last value is this week
  final List<int> weeks;

  static const double _maxHeight = 120;

  String _label(int i) {
    final ago = weeks.length - 1 - i;
    if (ago == 0) return 'This wk';
    if (ago == 1) return 'Last wk';
    return '$ago wk ago';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final peak = weeks.fold<int>(1, (m, v) => v > m ? v : m);

    return AppCard(
      child: SizedBox(
        height: _maxHeight + 48,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < weeks.length; i++)
              Expanded(
                child: Semantics(
                  label: '${_label(i)}: ${formatNumber(weeks[i])} steps',
                  excludeSemantics: true,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        weeks[i] >= 1000 ? '${(weeks[i] / 1000).round()}K' : '${weeks[i]}',
                        style: theme.textTheme.labelSmall?.tabular.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      SpringBuilder(
                        value: weeks[i] / peak * _maxHeight,
                        initialValue: 4,
                        spring: (m) => m.defaultSpatial,
                        builder: (context, h, _) => Container(
                          width: 28,
                          height: h < 4 ? 4 : h,
                          decoration: ShapeDecoration(
                            color: i == weeks.length - 1 ? scheme.primary : scheme.primaryContainer,
                            shape: context.isCupertino
                                ? RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(8))
                                : const StadiumBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _label(i),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: i == weeks.length - 1 ? FontWeight.w800 : FontWeight.w500,
                          color: i == weeks.length - 1 ? scheme.primary : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------

class _EngagementCard extends StatelessWidget {
  const _EngagementCard({required this.insights});

  final LeagueInsights insights;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final segments = [
      ('Regular', '${LeagueInsights.regularDays}+ days', insights.regularMembers, scheme.primary),
      ('Occasional', '1–${LeagueInsights.regularDays - 1} days', insights.occasionalMembers, scheme.tertiary),
      ('Inactive', '0 days', insights.inactiveMembers, scheme.outlineVariant),
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 14,
              child: Row(
                children: [
                  for (final (_, _, count, color) in segments)
                    if (count > 0) Expanded(flex: count, child: ColoredBox(color: color)),
                  if (insights.memberCount == 0)
                    Expanded(child: ColoredBox(color: scheme.surfaceContainerHighest)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          for (final (label, detail, count, color) in segments)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: ShapeDecoration(color: color, shape: const CircleBorder()),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: label,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          TextSpan(
                            text: '  walked $detail',
                            style: TextStyle(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  Text(
                    '$count',
                    style: theme.textTheme.titleSmallEmphasized.tabular,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({required this.league, required this.insights});

  final League league;
  final LeagueInsights insights;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final icons = AppIcons.of(context);
    final lonely = insights.memberCount <= 1;
    final canAdd = app.canAddChallenge(league);

    final text = lonely
        ? "It's just you so far. Share invite code ${league.inviteCode} with "
            'your team to get started.'
        : '${insights.inactiveMembers} '
            '${insights.inactiveMembers == 1 ? "member hasn't" : "members haven't"} '
            'walked this week. A short, beginner-friendly challenge (e.g. 3,000 '
            'steps a day for a week) is a gentle way to bring them back.';

    return AppCard(
      tone: CardTone.outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icons.idea, color: scheme.tertiary),
              const SizedBox(width: 12),
              Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
            ],
          ),
          if (!lonely) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: canAdd
                  ? OutlinedButton.icon(
                      onPressed: () => showAddChallengeFlow(context, league),
                      icon: Icon(icons.add),
                      label: const Text('Start a challenge'),
                    )
                  : Text(
                      'Challenge limit reached on the ${league.tier.label} plan.',
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
            ),
          ],
        ],
      ),
    );
  }
}
