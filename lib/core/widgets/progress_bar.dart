import 'package:flutter/material.dart';

import '../design/progress.dart';
import '../design/typography.dart';
import '../utils/formatters.dart';

/// progress toward a step target with "x / y steps" underneath, springs
/// to the new value
class StepProgressBar extends StatelessWidget {
  const StepProgressBar({super.key, required this.current, required this.target});

  final int current;
  final int target;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = target == 0 ? 0.0 : (current / target).clamp(0.0, 1.0);
    final done = current >= target;
    final small = theme.textTheme.bodySmall!;

    return Semantics(
      label: '${formatNumber(current)} of ${formatNumber(target)} steps',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppProgressBar(value: progress),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${formatNumber(current)} / ${formatNumber(target)} steps',
                  style: small.tabular.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Text(
                done ? 'Completed' : '${(progress * 100).round()}%',
                style: small.tabular.copyWith(
                  fontWeight: FontWeight.w500,
                  color: done ? theme.colorScheme.primary : theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
