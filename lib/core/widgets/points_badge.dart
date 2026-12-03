import 'package:flutter/material.dart';

import '../design/app_icons.dart';
import '../design/motion.dart';
import '../design/typography.dart';
import '../theme/brand_colors.dart';
import '../utils/formatters.dart';

/// gold pill with the points balance, gives a small spring pop when the
/// balance changes
class PointsBadge extends StatefulWidget {
  const PointsBadge({super.key, required this.points});

  final int points;

  @override
  State<PointsBadge> createState() => _PointsBadgeState();
}

class _PointsBadgeState extends State<PointsBadge> {
  double _scale = 1;

  @override
  void didUpdateWidget(PointsBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.points != widget.points) {
      setState(() => _scale = 1.08);
      Future<void>.delayed(const Duration(milliseconds: 140), () {
        if (mounted) setState(() => _scale = 1);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    return Semantics(
      label: '${formatNumber(widget.points)} points',
      excludeSemantics: true,
      child: SpringBuilder(
        value: _scale,
        spring: (m) => m.fastSpatial,
        builder: (context, scale, child) =>
            Transform.scale(scale: scale, child: child),
        child: Container(
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: ShapeDecoration(
            shape: const StadiumBorder(),
            color: brand.rewardContainer,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(AppIcons.of(context).points, size: 18, color: brand.reward),
              const SizedBox(width: 4),
              Text(
                formatNumber(widget.points),
                style: Theme.of(context).textTheme.labelLargeEmphasized.tabular.copyWith(
                      color: brand.onRewardContainer,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
