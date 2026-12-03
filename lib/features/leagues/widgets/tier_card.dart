import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/design/motion.dart';
import '../../../core/design/platform.dart';
import '../../../core/design/shapes.dart';
import '../../../core/design/typography.dart';
import '../../../data/models/league.dart';

/// selectable plan card used when hosting a league, selection animates the
/// border width with a spatial spring and the colors with an effects spring
class TierCard extends StatelessWidget {
  const TierCard({
    super.key,
    required this.tier,
    required this.selected,
    required this.onTap,
  });

  final LeagueTier tier;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ios = context.isCupertino;

    return Semantics(
      button: true,
      selected: selected,
      child: SpringBuilder(
        value: selected ? 1 : 0,
        spring: (m) => m.fastEffects,
        builder: (context, c, _) {
          final t = c.clamp(0.0, 1.0);
          final selectedBg = ios ? scheme.surfaceContainerLow : scheme.secondaryContainer;
          return PressableScale(
            child: Material(
              color: Color.lerp(scheme.surfaceContainerLow, selectedBg, t),
              shape: AppShapes.card(
                context,
                side: BorderSide(
                  color: Color.lerp(scheme.outlineVariant, scheme.primary, t)!,
                  width: 1 + t,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onTap();
                },
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        selected ? Icons.check_circle : Icons.circle_outlined,
                        color: selected ? scheme.primary : scheme.outline,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    tier.label,
                                    style: theme.textTheme.titleMediumEmphasized,
                                  ),
                                ),
                                Text(
                                  tier.price,
                                  style: theme.textTheme.titleSmallEmphasized
                                      .copyWith(color: scheme.primary),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            for (final feature in tier.features)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Row(
                                  children: [
                                    Icon(Icons.check, size: 16, color: scheme.primary),
                                    const SizedBox(width: 6),
                                    Expanded(child: Text(feature)),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
