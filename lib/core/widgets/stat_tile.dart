import 'package:flutter/material.dart';

import '../design/adaptive_widgets.dart';
import '../design/platform.dart';
import '../design/shapes.dart';
import '../design/typography.dart';

/// small card with an icon, a big value and a label, tonal icon tile on
/// Android (container color + matching on-color) and a Settings style solid
/// color tile with a white glyph on iOS
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    required this.containerColor,
    required this.onContainerColor,
  });

  final IconData icon;
  final String value;
  final String label;

  /// solid accent (iOS tile background)
  final Color color;

  /// tonal container + its readable foreground (Android tile)
  final Color containerColor;
  final Color onContainerColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ios = context.isCupertino;

    return Semantics(
      label: '$value $label',
      excludeSemantics: true,
      child: AppCard(
        child: Row(
          children: [
            DecoratedBox(
              decoration: ShapeDecoration(
                shape: AppShapes.iconTile(context),
                color: ios ? color : containerColor,
              ),
              child: Padding(
                padding: EdgeInsets.all(ios ? 7 : 10),
                child: Icon(
                  icon,
                  size: ios ? 20 : 22,
                  color: ios ? Colors.white : onContainerColor,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value, style: theme.textTheme.titleLargeEmphasized.tabular),
                  Text(
                    label,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
