import 'package:flutter/material.dart';

import '../../../core/design/app_icons.dart';
import '../../../services/step_tracking/step_source.dart';

/// shows whether the phone's step sensor is working. when it is, it's one
/// quiet line with a small live dot, problems get the error container and
/// a fix it button when permission is missing or the sensor can't be reached
class TrackingStatusBanner extends StatelessWidget {
  const TrackingStatusBanner({
    super.key,
    required this.status,
    required this.onRetry,
  });

  final StepTrackingStatus status;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final icons = AppIcons.of(context);
    final small = theme.textTheme.bodySmall;

    if (status == StepTrackingStatus.tracking ||
        status == StepTrackingStatus.idle ||
        status == StepTrackingStatus.starting) {
      final live = status == StepTrackingStatus.tracking;
      return Semantics(
        liveRegion: true,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: ShapeDecoration(
                shape: const CircleBorder(),
                color: live ? scheme.primary : scheme.outline,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                live
                    ? "Live · counting with your phone's step sensor"
                    : 'Connecting to the step sensor, start walking',
                style: small?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
          ],
        ),
      );
    }

    final (IconData icon, String text, String action) = switch (status) {
      StepTrackingStatus.permissionDenied => (
          icons.lock,
          'Allow physical activity access so WalkQuest can count your steps',
          'Allow',
        ),
      _ => (
          icons.sensorOff,
          'Step sensor not available. Check Motion & Fitness permission, '
              'or this device may not have one.',
          'Retry',
        ),
    };

    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        constraints: const BoxConstraints(minHeight: 48),
        decoration: ShapeDecoration(
          color: scheme.errorContainer,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: scheme.onErrorContainer),
            const SizedBox(width: 8),
            Expanded(
              child: Text(text, style: small?.copyWith(color: scheme.onErrorContainer)),
            ),
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(foregroundColor: scheme.onErrorContainer),
              child: Text(action),
            ),
          ],
        ),
      ),
    );
  }
}
