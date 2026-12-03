import 'package:flutter/material.dart';

import '../../core/design/adaptive_page.dart';
import '../../core/design/adaptive_widgets.dart';
import '../../core/design/app_icons.dart';
import '../../core/design/platform.dart';
import '../../core/design/typography.dart';
import '../../core/state/app_scope.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/league.dart';
import 'create_league_screen.dart';
import 'league_detail_screen.dart';
import 'widgets/join_league_dialog.dart';

/// "Leagues": private company leagues, join with a code or host your own
class LeaguesScreen extends StatelessWidget {
  const LeaguesScreen({super.key});

  Future<void> _join(BuildContext context) async {
    final app = AppScope.of(context);
    final code = await showAppSheet<String>(
      context,
      builder: (_) => const JoinLeagueSheet(),
    );
    if (code == null || !context.mounted) return;
    final error = app.joinLeague(code);
    showToast(context, error ?? 'You joined the league!');
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final icons = AppIcons.of(context);
    final ios = context.isCupertino;
    final leagues = app.leagues;
    final onHero = ios ? scheme.onSurface : scheme.onPrimaryContainer;

    return AppPage(
      title: 'Leagues',
      children: [
        AppCard(
          tone: CardTone.hero,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Walk together at work',
                style: theme.textTheme.headlineSmallEmphasized.copyWith(color: onHero),
              ),
              const SizedBox(height: 6),
              Text(
                'Companies pick a plan and host private step challenges for '
                'their employees. Got an invite code? Join below.',
                style: theme.textTheme.bodyMedium?.copyWith(color: onHero),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const CreateLeagueScreen()),
                    ),
                    icon: Icon(icons.business),
                    label: const Text('Host a league'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _join(context),
                    icon: Icon(icons.join),
                    label: const Text('Join with code'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SectionHeader('My leagues'),
        if (leagues.isEmpty)
          const AppCard(child: Text('You are not in any league yet.')),
        for (final league in leagues) ...[
          _LeagueTile(league: league),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _LeagueTile extends StatelessWidget {
  const _LeagueTile({required this.league});

  final League league;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final icons = AppIcons.of(context);
    final ios = context.isCupertino;

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => LeagueDetailScreen(leagueId: league.id)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: ShapeDecoration(
              color: scheme.secondaryContainer,
              // rounded square avatar contrasts with the round rank badges
              shape: ios
                  ? RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(12))
                  : RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: Text(
              initials(league.organization),
              style: theme.textTheme.titleSmallEmphasized
                  .copyWith(color: scheme.onSecondaryContainer),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(league.name, style: theme.textTheme.titleMediumEmphasized),
                const SizedBox(height: 2),
                Text(
                  '${league.organization} · ${league.tier.label} · '
                  '${league.memberCount} members',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          if (league.isAdmin)
            Container(
              margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: ShapeDecoration(
                color: scheme.tertiaryContainer,
                shape: const StadiumBorder(),
              ),
              child: Text(
                'Admin',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onTertiaryContainer,
                ),
              ),
            ),
          Icon(icons.chevron, color: scheme.onSurfaceVariant),
        ],
      ),
    );
  }
}
