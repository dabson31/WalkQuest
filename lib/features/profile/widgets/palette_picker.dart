import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/design/motion.dart';
import '../../../core/design/platform.dart';
import '../../../core/theme/app_palette.dart';

/// row of round swatches, one per [AppPalette], each split into its three
/// key colors (primary on top, secondary and tertiary underneath). the
/// selected one gets a ring and a check that spring in
class PalettePicker extends StatelessWidget {
  const PalettePicker({super.key, required this.selected, required this.onChanged});

  final AppPalette selected;
  final ValueChanged<AppPalette> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final palette in AppPalette.values)
          Expanded(
            child: _Swatch(
              palette: palette,
              selected: palette == selected,
              onTap: () {
                HapticFeedback.selectionClick();
                onChanged(palette);
              },
            ),
          ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.palette, required this.selected, required this.onTap});

  final AppPalette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (primary, secondary, tertiary) = palette.swatch;

    return Semantics(
      button: true,
      selected: selected,
      label: '${palette.label} colors',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: PressableScale(
          child: SpringBuilder(
            value: selected ? 1 : 0,
            spring: (m) => m.fastSpatial,
            builder: (context, v, _) {
              final t = v.clamp(0.0, 1.0);
              return Column(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Color.lerp(scheme.outlineVariant, scheme.onSurface, t)!,
                        width: 1 + 1.5 * t,
                      ),
                    ),
                    child: CustomPaint(
                      painter: _SwatchPainter(primary, secondary, tertiary),
                      child: Center(
                        child: Transform.scale(
                          scale: math.max(0.0, v),
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: scheme.surface,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              context.isCupertino
                                  ? CupertinoIcons.checkmark_alt
                                  : Icons.check_rounded,
                              size: 16,
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    palette.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// top half primary, bottom right secondary, bottom left tertiary
class _SwatchPainter extends CustomPainter {
  const _SwatchPainter(this.primary, this.secondary, this.tertiary);

  final Color primary;
  final Color secondary;
  final Color tertiary;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()..isAntiAlias = true;
    canvas.drawArc(rect, math.pi, math.pi, true, paint..color = primary);
    canvas.drawArc(rect, 0, math.pi / 2, true, paint..color = secondary);
    canvas.drawArc(rect, math.pi / 2, math.pi / 2, true, paint..color = tertiary);
  }

  @override
  bool shouldRepaint(_SwatchPainter old) =>
      old.primary != primary || old.secondary != secondary || old.tertiary != tertiary;
}
