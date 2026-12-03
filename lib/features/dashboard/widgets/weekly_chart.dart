import 'package:flutter/material.dart';

import '../../../core/design/adaptive_widgets.dart';
import '../../../core/design/motion.dart';
import '../../../core/design/platform.dart';
import '../../../core/design/typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/step_day.dart';

/// 7 day bar chart, bars spring to their height. goal met is primary,
/// missed is primary container, today is tertiary
class WeeklyChart extends StatelessWidget {
  const WeeklyChart({super.key, required this.days, required this.goal});

  final List<StepDay> days;
  final int goal;

  static const double _maxBarHeight = 110;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = days.fold<int>(0, (sum, d) => sum + d.steps);
    final peak = days.fold<int>(goal, (m, d) => d.steps > m ? d.steps : m);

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
                style: theme.textTheme.bodySmall?.tabular.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: _maxBarHeight + 26,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < days.length; i++)
                  Expanded(
                    child: _Bar(
                      day: days[i],
                      height: peak == 0 ? 0 : days[i].steps / peak * _maxBarHeight,
                      metGoal: days[i].steps >= goal,
                      isToday: i == days.length - 1,
                    ),
                  ),
              ],
            ),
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = isToday
        ? scheme.tertiary
        : metGoal
            ? scheme.primary
            : scheme.primaryContainer;

    return Semantics(
      label: '${formatLongDate(day.date)}: ${formatNumber(day.steps)} steps',
      excludeSemantics: true,
      child: Tooltip(
        message: '${formatNumber(day.steps)} steps',
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            SpringBuilder(
              value: height < 6 ? 6 : height,
              initialValue: 6,
              spring: (m) => m.defaultSpatial,
              builder: (context, h, _) => Container(
                width: 22,
                height: h < 0 ? 0 : h,
                decoration: ShapeDecoration(
                  color: color,
                  shape: context.isCupertino
                      ? RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(7))
                      : const StadiumBorder(),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              weekdayInitial(day.date),
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                color: isToday ? scheme.tertiary : scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
