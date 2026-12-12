import 'package:flutter/material.dart';

import '../design/app_icons.dart';
import '../design/motion.dart';
import '../design/typography.dart';
import '../theme/brand_colors.dart';
import '../utils/formatters.dart';

/// the points balance in the top bar, a small gold mark and the number, no
/// pill around it so the bar stays quiet. the number tweens when it changes
class PointsBadge extends StatelessWidget {
  const PointsBadge({super.key, required this.points});

  final int points;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: '${formatNumber(points)} points',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(AppIcons.of(context).points, size: 16, color: context.brand.reward),
            const SizedBox(width: 4),
            SpringBuilder(
              value: points.toDouble(),
              spring: (m) => m.defaultEffects,
              builder: (context, v, _) => Text(
                formatNumber(v.round()),
                style: theme.textTheme.labelLargeEmphasized.tabular
                    .copyWith(color: theme.colorScheme.onSurface),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
