import 'package:flutter/material.dart';

import '../../../core/design/adaptive_widgets.dart';
import '../../../core/design/motion.dart';
import '../../../core/design/typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/step_day.dart';

/// 7 day bar chart with one accent: today is the accent, every other day is
/// a neutral step (darker when the goal was met, lighter when it wasn't).
/// the dashed line is the daily goal, it's the app's one signature detail
/// and only shows up where a goal exists. bars grow with a transform, not
/// by animating their height
class WeeklyChart extends StatelessWidget {
  const WeeklyChart({super.key, required this.days, required this.goal});

  final List<StepDay> days;
  final int goal;

  static const double _chartHeight = 112;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.labelSmall?.tabular.copyWith(color: scheme.onSurfaceVariant);
    final total = days.fold<int>(0, (sum, d) => sum + d.steps);
    final peak = days.fold<int>(goal, (m, d) => d.steps > m ? d.steps : m);
    final goalY = peak == 0 ? 0.0 : goal / peak * _chartHeight;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Last 7 days', style: theme.textTheme.titleSmallEmphasized),
              ),
              Text(
                '${formatNumber(total)} steps',
                style: theme.textTheme.bodySmall?.tabular.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: _chartHeight,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (var i = 0; i < days.length; i++)
                        Expanded(
                          child: _Bar(
                            day: days[i],
                            height: peak == 0 ? 0 : days[i].steps / peak * _chartHeight,
                            metGoal: days[i].steps >= goal,
                            isToday: i == days.length - 1,
                          ),
                        ),
                    ],
                  ),
                ),
                // the goal line sits on top of the bars, its label rides on it
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: goalY,
                  child: IgnorePointer(
                    child: CustomPaint(
                      size: const Size.fromHeight(1),
                      painter: _DashedLinePainter(color: scheme.onSurfaceVariant),
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  // under the line when the goal is the tallest thing, so the
                  // label never runs into the card title
                  bottom: goalY > _chartHeight - 20 ? goalY - 18 : goalY + 4,
                  child: Text('Goal ${formatNumber(goal)}', style: muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < days.length; i++)
                Expanded(
                  child: Text(
                    weekdayInitial(days[i].date),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: i == days.length - 1 ? FontWeight.w500 : FontWeight.w400,
                      color: i == days.length - 1 ? scheme.primary : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.day,
    required this.height,
    required this.metGoal,
    required this.isToday,
  });

  final StepDay day;
  final double height;
  final bool metGoal;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = isToday
        ? scheme.primary
        : scheme.onSurface.withValues(alpha: metGoal ? 0.28 : 0.12);
    final h = height < 4 ? 4.0 : height;

    return Semantics(
      label: '${formatLongDate(day.date)}: ${formatNumber(day.steps)} steps',
      excludeSemantics: true,
      child: Tooltip(
        message: '${formatNumber(day.steps)} steps',
        child: Align(
          alignment: Alignment.bottomCenter,
          child: SpringBuilder(
            value: 1,
            initialValue: 0,
            spring: (m) => m.defaultSpatial,
            builder: (context, t, child) => Transform.scale(
              scaleY: t.clamp(0.0, 1.0),
              alignment: Alignment.bottomCenter,
              child: child,
            ),
            child: Container(
              width: 20,
              height: h,
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const dash = 4.0;
    const gap = 4.0;
    for (var x = 0.0; x < size.width; x += dash + gap) {
      canvas.drawLine(Offset(x, 0), Offset(x + dash, 0), paint);
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter old) => old.color != color;
}
