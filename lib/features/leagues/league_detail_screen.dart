import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/design/adaptive_page.dart';
import '../../core/design/adaptive_widgets.dart';
import '../../core/design/app_icons.dart';
import '../../core/design/platform.dart';
import '../../core/design/shapes.dart';
import '../../core/design/typography.dart';
import '../../core/state/app_scope.dart';
import '../../core/utils/dates.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/leaderboard_list.dart';
import '../../core/widgets/progress_bar.dart';
import '../../data/models/league.dart';
import 'company_dashboard_screen.dart';
import 'widgets/add_challenge_dialog.dart';

/// one league: invite code (admins), challenges, and the weekly leaderboard
class LeagueDetailScreen extends StatelessWidget {
  const LeagueDetailScreen({super.key, required this.leagueId});

  final String leagueId;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final icons = AppIcons.of(context);
    final league = app.leagueById(leagueId);
    final challenges = app.activeChallenges(league);
    final maxMembers = league.tier.maxMembers;

    return AppPage(
      title: league.name,
      actions: [
        if (league.isAdmin)
          IconButton(
            tooltip: 'New challenge',
            onPressed: app.canAddChallenge(league)
                ? () => showAddChallengeFlow(context, league)
                : null,
            icon: Icon(icons.add),
          ),
      ],
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(league.organization, style: theme.textTheme.titleMediumEmphasized),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: ShapeDecoration(
                      color: scheme.secondaryContainer,
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      '${league.tier.label} plan',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                maxMembers == null
                    ? '${league.memberCount} members'
                    : '${league.memberCount} / $maxMembers members',
                style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        if (league.isAdmin) ...[
          const SizedBox(height: 12),
          _DashboardEntry(leagueId: league.id),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Invite code', style: theme.textTheme.labelLargeEmphasized),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: SelectableText(
                        league.inviteCode,
                        style: theme.textTheme.headlineSmallEmphasized.copyWith(letterSpacing: 2),
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Copy code',
                      icon: Icon(icons.copy),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: league.inviteCode));
                        HapticFeedback.lightImpact();
                        showToast(context, 'Invite code copied');
                      },
                    ),
                  ],
                ),
                Text(
                  'Share this code with your employees so they can join.',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
        SectionHeader(
          'Active challenges',
          trailing: league.isAdmin
              ? Text(
                  '${challenges.length}/${league.tier.maxActiveChallenges}',
                  style: theme.textTheme.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
                )
              : null,
        ),
        if (challenges.isEmpty)
          AppCard(
            child: Text(
              league.isAdmin
                  ? 'No challenges yet. Tap + to create the first one.'
                  : 'No active challenges right now.',
            ),
          ),
        for (final c in challenges) ...[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(c.title, style: theme.textTheme.titleSmallEmphasized)),
                    Text(
                      daysLeftLabel(daysLeft(c.endDate, app.today)),
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Reward: ${c.reward} · Goal ${formatNumber(c.targetSteps)} steps',
                  style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                StepProgressBar(current: app.challengeSteps(c), target: c.targetSteps),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (league.isAdmin && !app.canAddChallenge(league))
          Text(
            'Your ${league.tier.label} plan is at its challenge limit. '
            'Upgrade to run more at once.',
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        const SectionHeader('This week'),
        LeaderboardList(entries: app.leagueLeaderboard(league)),
      ],
    );
  }
}

/// admin only entry to the company dashboard with a live preview of the
/// headline numbers
class _DashboardEntry extends StatelessWidget {
  const _DashboardEntry({required this.leagueId});

  final String leagueId;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final icons = AppIcons.of(context);
    final ios = context.isCupertino;
    final insights = app.leagueInsights(app.leagueById(leagueId));
    final change = insights.weekOverWeekChange;
    final fg = ios ? scheme.onSurface : scheme.onPrimaryContainer;

    return AppCard(
      tone: CardTone.hero,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => CompanyDashboardScreen(leagueId: leagueId)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: ShapeDecoration(
              color: scheme.tertiaryContainer,
              shape: ios ? const CircleBorder() : AppShapes.cookie,
            ),
            child: Icon(icons.insights, color: scheme.onTertiaryContainer),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Company dashboard',
                  style: theme.textTheme.titleMediumEmphasized.copyWith(color: fg),
                ),
                const SizedBox(height: 2),
                Text(
                  '${(insights.participationRate * 100).round()}% participation'
                  '${change == null ? '' : ' · ${change >= 0 ? '+' : ''}${(change * 100).round()}% steps vs last week'}',
                  style: theme.textTheme.bodySmall?.copyWith(color: fg),
                ),
              ],
            ),
          ),
          Icon(icons.chevron, color: fg),
        ],
      ),
    );
  }
}
