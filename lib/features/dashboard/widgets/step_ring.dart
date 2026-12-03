import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/design/app_icons.dart';
import '../../../core/design/motion.dart';
import '../../../core/design/platform.dart';
import '../../../core/design/shapes.dart';
import '../../../core/design/typography.dart';
import '../../../core/utils/formatters.dart';

/// the Today screen's hero, today's steps vs the daily goal. the ring
/// springs to every new value (interruptible), on Android it's the M3
/// Expressive wavy indicator and when the goal is reached the center badge
/// morphs from a circle into a 9 sided cookie shape, on iOS it's a smooth
/// gradient ring and the check badge pops with a spring, and a medium
/// haptic fires the moment the goal is hit
class StepRing extends StatefulWidget {
  const StepRing({super.key, required this.steps, required this.goal});

  final int steps;
  final int goal;

  @override
  State<StepRing> createState() => _StepRingState();
}

class _StepRingState extends State<StepRing> {
  bool get _reached => widget.steps >= widget.goal;

  @override
  void didUpdateWidget(StepRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    final wasReached = oldWidget.steps >= oldWidget.goal;
    if (!wasReached && _reached) HapticFeedback.mediumImpact();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ios = context.isCupertino;
    final progress = widget.goal == 0 ? 0.0 : widget.steps / widget.goal;

    return Semantics(
      label: '${formatNumber(widget.steps)} of ${formatNumber(widget.goal)} steps today'
          '${_reached ? ', goal reached' : ''}',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: 220,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SpringBuilder(
              value: progress.clamp(0.0, 1.0),
              initialValue: 0,
              spring: (m) => m.slowSpatial,
              builder: (context, v, _) => CustomPaint(
                size: const Size.square(220),
                painter: _RingPainter(
                  progress: v.clamp(0.0, 1.0),
                  wavy: !ios,
                  track: ios ? scheme.surfaceContainerHighest : scheme.secondaryContainer,
                  colors: ios
                      ? [scheme.primary, Color.lerp(scheme.primary, scheme.tertiary, 0.6)!]
                      : [scheme.primary, scheme.primary],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(34),
              child: FittedBox(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _GoalBadge(reached: _reached),
                    const SizedBox(height: 6),
                    Text(
                      formatNumber(widget.steps),
                      style: theme.textTheme.displaySmallEmphasized.tabular,
                    ),
                    Text(
                      _reached ? 'Goal reached!' : 'of ${formatNumber(widget.goal)} steps',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: _reached ? FontWeight.w700 : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalBadge extends StatelessWidget {
  const _GoalBadge({required this.reached});

  final bool reached;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final icons = AppIcons.of(context);
    final ios = context.isCupertino;

    return SpringBuilder(
      value: reached ? 1 : 0,
      spring: (m) => m.defaultSpatial,
      builder: (context, t, _) => SpringBuilder(
        value: reached ? 1 : 0,
        spring: (m) => m.defaultEffects,
        builder: (context, c, _) {
          final colorT = c.clamp(0.0, 1.0);
          final shapeT = t.clamp(0.0, 1.0);
          // iOS: symbol-style pop (scale overshoot), Android: shape morph
          final scale = ios ? 1 + 0.25 * math.sin(math.pi * shapeT) : 1.0;
          final ShapeBorder shape = ios
              ? const CircleBorder()
              : ShapeBorder.lerp(const CircleBorder(), AppShapes.cookie9, shapeT)!;
          return Transform.scale(
            scale: scale,
            child: Container(
              width: 44,
              height: 44,
              decoration: ShapeDecoration(
                shape: shape,
                color: Color.lerp(scheme.surfaceContainerHighest, scheme.tertiaryContainer, colorT),
              ),
              child: Icon(
                reached ? icons.goalReached : icons.walk,
                size: 24,
                color: Color.lerp(scheme.primary, scheme.onTertiaryContainer, colorT),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.wavy,
    required this.track,
    required this.colors,
  });

  final double progress;
  final bool wavy;
  final Color track;
  final List<Color> colors;

  static const double _stroke = 16;
  static const double _start = -math.pi / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - _stroke / 2 - 4;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = wavy ? 10 : _stroke,
    );
    if (progress <= 0.001) return;

    final sweep = 2 * math.pi * progress;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = wavy ? 10 : _stroke
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        colors: colors,
        transform: const GradientRotation(_start),
      ).createShader(rect);

    if (!wavy || progress >= 1) {
      canvas.drawArc(rect, _start, sweep, false, paint);
      return;
    }

    // m3 Expressive wavy arc: the radius ripples along the sweep
    const waves = 14.0;
    const amplitude = 3.0;
    final path = Path();
    const steps = 240;
    for (var i = 0; i <= steps; i++) {
      final a = _start + sweep * i / steps;
      final r = radius + amplitude * math.sin(waves * (a - _start));
      final p = Offset(center.dx + r * math.cos(a), center.dy + r * math.sin(a));
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress ||
      old.wavy != wavy ||
      old.track != track ||
      old.colors.first != colors.first ||
      old.colors.last != colors.last;
}
