import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/design/adaptive_widgets.dart';
import '../../../core/design/typography.dart';
import '../../../core/state/app_scope.dart';
import '../../../data/models/league.dart';

/// what the admin typed in the "New challenge" sheet
class ChallengeDraft {
  const ChallengeDraft({
    required this.title,
    required this.targetSteps,
    required this.durationDays,
    required this.reward,
  });

  final String title;
  final int targetSteps;
  final int durationDays;
  final String reward;
}

/// content of the "New challenge" bottom sheet (open it with
/// `showAppSheet`), pops with a [ChallengeDraft] or null if dismissed
class AddChallengeSheet extends StatefulWidget {
  const AddChallengeSheet({super.key});

  @override
  State<AddChallengeSheet> createState() => _AddChallengeSheetState();
}

class _AddChallengeSheetState extends State<AddChallengeSheet> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _target = TextEditingController(text: '50000');
  final _reward = TextEditingController();
  int _days = 14;

  @override
  void dispose() {
    _title.dispose();
    _target.dispose();
    _reward.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(ChallengeDraft(
      title: _title.text,
      targetSteps: int.parse(_target.text),
      durationDays: _days,
      reward: _reward.text,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('New challenge', style: theme.textTheme.headlineSmallEmphasized),
            const SizedBox(height: 20),
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Challenge name'),
              textCapitalization: TextCapitalization.sentences,
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _target,
              decoration: const InputDecoration(labelText: 'Target steps'),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (v) {
                final n = int.tryParse(v ?? '');
                return (n == null || n <= 0) ? 'Enter a number above 0' : null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _reward,
              decoration: const InputDecoration(
                labelText: 'Reward (optional)',
                hintText: 'e.g. Team lunch',
              ),
            ),
            const SizedBox(height: 20),
            Text('Duration', style: theme.textTheme.titleSmallEmphasized),
            const SizedBox(height: 8),
            AdaptiveSegmented<int>(
              segments: const {7: '1 week', 14: '2 weeks', 30: '1 month'},
              selected: _days,
              onChanged: (d) => setState(() => _days = d),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _submit, child: const Text('Create challenge')),
          ],
        ),
      ),
    );
  }
}

/// opens the "New challenge" sheet and creates the challenge for [league],
/// shared by the league screen and the company dashboard
Future<void> showAddChallengeFlow(BuildContext context, League league) async {
  final app = AppScope.of(context);
  final draft = await showAppSheet<ChallengeDraft>(
    context,
    builder: (_) => const AddChallengeSheet(),
  );
  if (draft == null || !context.mounted) return;
  final error = app.addChallenge(
    league,
    title: draft.title,
    targetSteps: draft.targetSteps,
    durationDays: draft.durationDays,
    reward: draft.reward,
  );
  if (error == null) HapticFeedback.mediumImpact();
  showToast(context, error ?? 'Challenge created.');
}
