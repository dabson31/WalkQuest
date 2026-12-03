import 'package:flutter/material.dart';

import '../../../core/design/typography.dart';

/// content of the "Join a league" bottom sheet (open it with
/// `showAppSheet`), pops with the typed invite code or null if dismissed
class JoinLeagueSheet extends StatefulWidget {
  const JoinLeagueSheet({super.key});

  @override
  State<JoinLeagueSheet> createState() => _JoinLeagueSheetState();
}

class _JoinLeagueSheetState extends State<JoinLeagueSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => Navigator.of(context).pop(_controller.text);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Join a league', style: theme.textTheme.headlineSmallEmphasized),
        const SizedBox(height: 6),
        Text(
          'Enter the invite code your company shared with you.',
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            labelText: 'Invite code',
            helperText: 'Demo code: ACME-2026',
          ),
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 20),
        FilledButton(onPressed: _submit, child: const Text('Join league')),
      ],
    );
  }
}
