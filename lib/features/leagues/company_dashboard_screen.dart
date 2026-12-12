import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/design/adaptive_page.dart';
import '../../core/design/adaptive_widgets.dart';
import '../../core/design/app_icons.dart';
import '../../core/design/motion.dart';
import '../../core/design/progress.dart';
import '../../core/design/typography.dart';
import '../../core/state/app_scope.dart';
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
                value: _compact(insights.teamStepsThisWeek),
                label: 'Team steps',
                detail: 'this week',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatTile(
                value: formatNumber(insights.avgDailyStepsPerMember),
                label: 'Daily average',
                detail: 'steps per member',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: StatTile(
                value: insights.mostImproved == null
                    ? '—'
                    : '+${_compact(insights.mostImprovedGain)}',
                label: 'Most improved',
                detail: insights.mostImproved == null
                    ? 'no change vs last week'
                    : '${insights.mostImproved!.name} vs last week',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatTile(
                value: seats == null
                    ? '${insights.memberCount}'
                    : '${insights.memberCount} / $seats',
                label: seats == null ? 'Members' : 'Seats used',
                detail: seats == null ? 'unlimited plan' : 'on this plan',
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
    final fg = scheme.onSurface;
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
            Text(
              'Participation',
              style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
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
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      '${insights.activeMembers} of ${insights.memberCount} '
                      'members walked this week',
                      style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AppProgressBar(value: insights.participationRate),
            if (change != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    up ? icons.trendUp : icons.trendDown,
                    size: 16,
                    color: up ? scheme.primary : scheme.error,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${up ? '+' : ''}${(change * 100).round()}% team steps vs last week',
                      style: theme.textTheme.bodySmall?.tabular.copyWith(
                        color: up ? scheme.primary : scheme.error,
                      ),
                    ),
                  ),
                ],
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
                          color: i == weeks.length - 1 ? scheme.onSurface : scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      SpringBuilder(
                        value: 1,
                        initialValue: 0,
                        spring: (m) => m.defaultSpatial,
                        builder: (context, t, child) => Transform.scale(
                          scaleY: t.clamp(0.0, 1.0),
                          alignment: Alignment.bottomCenter,
                          child: child,
                        ),
                        child: Container(
                          width: 28,
                          height: (weeks[i] / peak * _maxHeight).clamp(4.0, _maxHeight),
                          decoration: BoxDecoration(
                            color: i == weeks.length - 1
                                ? scheme.primary
                                : scheme.onSurface.withValues(alpha: 0.16),
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _label(i),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: i == weeks.length - 1 ? FontWeight.w500 : FontWeight.w400,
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
      ('Occasional', '1–${LeagueInsights.regularDays - 1} days', insights.occasionalMembers, scheme.primary.withValues(alpha: 0.4)),
      ('Inactive', '0 days', insights.inactiveMembers, scheme.outlineVariant),
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 12,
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
          const SizedBox(height: 12),
          for (final (label, detail, count, color) in segments)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: ShapeDecoration(color: color, shape: const CircleBorder()),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: label,
                            style: const TextStyle(fontWeight: FontWeight.w500),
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
              Icon(icons.idea, size: 20, color: scheme.onSurfaceVariant),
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
