import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/design/app_icons.dart';
import '../../../core/design/motion.dart';
import '../../../core/design/platform.dart';
import '../../../core/design/typography.dart';
import '../../../core/utils/formatters.dart';

/// the Today screen's hero and the one bright thing on it, today's steps vs
/// the daily goal. one accent color on a neutral track, the ring springs to
/// every new value (interruptible), wavy on Android like the M3 progress
/// indicator and smooth on iOS. when the goal is reached the badge fills
/// with the accent and a medium haptic fires, no pops or shape morphs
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
                  track: scheme.surfaceContainerHighest,
                  color: scheme.primary,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(32),
              child: FittedBox(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _GoalBadge(reached: _reached),
                    const SizedBox(height: 8),
                    Text(
                      formatNumber(widget.steps),
                      style: theme.textTheme.displaySmallEmphasized.tabular,
                    ),
                    Text(
                      _reached ? 'Goal reached' : 'of ${formatNumber(widget.goal)} steps',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: _reached ? scheme.primary : scheme.onSurfaceVariant,
                        fontWeight: _reached ? FontWeight.w500 : null,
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

    return SpringBuilder(
      value: reached ? 1 : 0,
      spring: (m) => m.defaultEffects,
      builder: (context, c, _) {
        final t = c.clamp(0.0, 1.0);
        return Container(
          width: 40,
          height: 40,
          decoration: ShapeDecoration(
            shape: const CircleBorder(),
            color: Color.lerp(scheme.surfaceContainerHighest, scheme.primary, t),
          ),
          child: Icon(
            reached ? icons.goalReached : icons.walk,
            size: 20,
            color: Color.lerp(scheme.onSurfaceVariant, scheme.onPrimary, t),
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.wavy,
    required this.track,
    required this.color,
  });

  final double progress;
  final bool wavy;
  final Color track;
  final Color color;

  static const double _stroke = 16;
  static const double _start = -math.pi / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - _stroke / 2 - 4;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final width = wavy ? 12.0 : _stroke;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
    if (progress <= 0.001) return;

    final sweep = 2 * math.pi * progress;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..color = color;

    if (!wavy || progress >= 1) {
      canvas.drawArc(rect, _start, sweep, false, paint);
      return;
    }

    // m3 wavy arc: the radius ripples gently along the sweep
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
      old.color != color;
}
