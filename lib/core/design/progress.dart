import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'motion.dart';
import 'platform.dart';

/// linear progress that springs to its value, wavy M3 Expressive indicator
/// with a gap and stop dot on Android, smooth thick rounded bar on iOS
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({super.key, required this.value});

  /// 0.0 – 1.0
  final double value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ios = context.isCupertino;
    return SpringBuilder(
      value: value.clamp(0.0, 1.0),
      initialValue: 0,
      spring: (m) => m.defaultSpatial,
      builder: (context, v, _) => SizedBox(
        height: 12,
        width: double.infinity,
        child: CustomPaint(
          painter: _BarPainter(
            progress: v.clamp(0.0, 1.0),
            wavy: !ios,
            indicator: scheme.primary,
            track: ios ? scheme.surfaceContainerHighest : scheme.secondaryContainer,
            stop: scheme.primary,
          ),
        ),
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter({
    required this.progress,
    required this.wavy,
    required this.indicator,
    required this.track,
    required this.stop,
  });

  final double progress;
  final bool wavy;
  final Color indicator;
  final Color track;
  final Color stop;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.height / 2;
    final stroke = wavy ? 4.0 : 8.0;
    final cap = stroke / 2;
    final end = size.width * progress;
    const gap = 6.0;

    final trackPaint = Paint()
      ..color = track
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    final indicatorPaint = Paint()
      ..color = indicator
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // track (after the indicator, with a gap on Android)
    final trackStart = wavy ? end + gap + cap : cap;
    if (trackStart < size.width - cap) {
      canvas.drawLine(Offset(trackStart, mid), Offset(size.width - cap, mid), trackPaint);
    }
    if (wavy && progress < 1) {
      canvas.drawCircle(Offset(size.width - cap, mid), 2, Paint()..color = stop);
    }

    if (end <= cap) return;
    if (!wavy || progress >= 1) {
      canvas.drawLine(Offset(cap, mid), Offset(end - cap, mid), indicatorPaint..style = PaintingStyle.fill);
      return;
    }
    final path = Path()..moveTo(cap, mid);
    const wavelength = 18.0;
    const amplitude = 2.5;
    for (var x = cap; x <= end - cap; x += 1) {
      path.lineTo(x, mid + amplitude * math.sin(2 * math.pi * x / wavelength));
    }
    canvas.drawPath(path, indicatorPaint);
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.progress != progress ||
      old.wavy != wavy ||
      old.indicator != indicator ||
      old.track != track;
}
