import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/design/adaptive_page.dart';
import '../../core/design/adaptive_widgets.dart';
import '../../core/state/app_scope.dart';
import '../../data/models/league.dart';
import 'league_detail_screen.dart';
import 'widgets/tier_card.dart';

/// a company picks a plan and creates its private league, checkout is
/// mocked in the MVP so tapping "Create" just creates it
class CreateLeagueScreen extends StatefulWidget {
  const CreateLeagueScreen({super.key});

  @override
  State<CreateLeagueScreen> createState() => _CreateLeagueScreenState();
}

class _CreateLeagueScreenState extends State<CreateLeagueScreen> {
  final _formKey = GlobalKey<FormState>();
  final _organization = TextEditingController();
  final _name = TextEditingController();
  LeagueTier _tier = LeagueTier.business;

  @override
  void dispose() {
    _organization.dispose();
    _name.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      (value == null || value.trim().isEmpty) ? 'Required' : null;

  void _create() {
    if (!_formKey.currentState!.validate()) return;
    HapticFeedback.mediumImpact();
    final league = AppScope.of(context).hostLeague(
      organization: _organization.text,
      name: _name.text,
      tier: _tier,
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => LeagueDetailScreen(leagueId: league.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Form(
      key: _formKey,
      child: AppPage(
        title: 'Host a league',
        children: [
          AppCard(
            child: Column(
              children: [
                TextFormField(
                  controller: _organization,
                  decoration: const InputDecoration(labelText: 'Company / organization'),
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  validator: _required,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(
                    labelText: 'League name',
                    hintText: 'e.g. Office Steps League',
                  ),
                  textCapitalization: TextCapitalization.words,
                  validator: _required,
                ),
              ],
            ),
          ),
          const SectionHeader('Choose a plan'),
          for (final tier in LeagueTier.values) ...[
            TierCard(
              tier: tier,
              selected: tier == _tier,
              onTap: () => setState(() => _tier = tier),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _create,
            child: Text('Create league · ${_tier.price}'),
          ),
          const SizedBox(height: 8),
          Text(
            'Payments are simulated in this MVP.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
