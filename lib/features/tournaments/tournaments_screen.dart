import 'package:flutter/material.dart';

import '../../core/design/adaptive_page.dart';
import '../../core/design/adaptive_widgets.dart';
import '../../core/state/app_scope.dart';
import 'widgets/tournament_card.dart';

/// "Compete": the free monthly public tournament + brand-sponsored challenges
class TournamentsScreen extends StatelessWidget {
  const TournamentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final monthly = app.monthlyTournament;
    final sponsored = app.sponsoredTournaments;

    return AppPage(
      title: 'Compete',
      children: [
        const SectionHeader('Monthly public tournament'),
        if (monthly != null)
          TournamentCard(tournament: monthly, hero: true)
        else
          const AppCard(child: Text('No tournament this month yet.')),
        const SectionHeader('Sponsored challenges'),
        for (final t in sponsored) ...[
          TournamentCard(tournament: t),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
