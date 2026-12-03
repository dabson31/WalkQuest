import 'package:flutter/material.dart';

import '../../../core/design/app_icons.dart';
import '../../../services/step_tracking/step_source.dart';

/// shows whether the phone's step sensor is working, with a fix it button
/// when permission is missing or the sensor can't be reached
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

    final (IconData icon, Color fg, Color bg, String text, String? action) =
        switch (status) {
      StepTrackingStatus.tracking => (
          icons.sensor,
          scheme.onSecondaryContainer,
          scheme.secondaryContainer,
          "Live: counting with your phone's step sensor",
          null,
        ),
      StepTrackingStatus.idle || StepTrackingStatus.starting => (
          icons.waiting,
          scheme.onSurfaceVariant,
          scheme.surfaceContainerHighest,
          'Connecting to step sensor… start walking',
          null,
        ),
      StepTrackingStatus.permissionDenied => (
          icons.lock,
          scheme.onErrorContainer,
          scheme.errorContainer,
          'Allow physical activity access so WalkQuest can count your steps.',
          'Allow',
        ),
      StepTrackingStatus.unavailable => (
          icons.sensorOff,
          scheme.onErrorContainer,
          scheme.errorContainer,
          'Step sensor not available. Check Motion & Fitness permission, '
              'or this device may not have one.',
          'Retry',
        ),
    };

    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
        constraints: const BoxConstraints(minHeight: 48),
        decoration: ShapeDecoration(
          color: bg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: fg),
            const SizedBox(width: 10),
            Expanded(
              child: Text(text, style: theme.textTheme.bodySmall?.copyWith(color: fg)),
            ),
            if (action != null)
              TextButton(
                onPressed: onRetry,
                style: TextButton.styleFrom(foregroundColor: fg),
                child: Text(action),
              ),
          ],
        ),
      ),
    );
  }
}
