import 'package:flutter/material.dart';

import '../../bootstrap.dart';
import '../../core/design/adaptive_page.dart';
import '../../core/design/adaptive_widgets.dart';
import '../../core/design/app_icons.dart';
import '../../core/design/platform.dart';
import '../../core/design/typography.dart';
import '../../core/state/app_scope.dart';
import '../../core/state/app_settings.dart';
import '../../core/theme/brand_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/stat_tile.dart';
import 'widgets/palette_picker.dart';

/// profile, daily goal, personal stats, how points work and appearance
/// (theme + design language preview)
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  /// beginner friendly goal presets, target users might be new to
  /// exercise or have knee problems so there's a gentle option
  static const _goals = {3000: 'Gentle', 6000: 'Active', 10000: 'Athlete'};

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brand = context.brand;
    final icons = AppIcons.of(context);
    final user = app.user;
    final week = app.lastDays(7);
    final bestDay = week.fold<int>(0, (m, d) => d.steps > m ? d.steps : m);
    final engine = app.pointsEngine;

    return AppPage(
      title: 'Profile',
      children: [
        AppCard(
          tone: CardTone.hero,
          child: Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: scheme.tertiaryContainer,
                child: Text(
                  initials(user.name),
                  style: theme.textTheme.titleLargeEmphasized
                      .copyWith(color: scheme.onTertiaryContainer),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name, style: theme.textTheme.headlineSmallEmphasized),
                    Text(
                      '${formatNumber(user.lifetimePoints)} points earned all-time',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SectionHeader('Daily goal'),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AdaptiveSegmented<int>(
                segments: _goals,
                selected: _goals.containsKey(user.dailyGoal) ? user.dailyGoal : null,
                onChanged: app.setDailyGoal,
              ),
              const SizedBox(height: 12),
              Text(
                '${formatNumber(user.dailyGoal)} steps a day. New to walking or '
                'have sore knees? Start Gentle and move up when it feels easy.',
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        const SectionHeader('Last 7 days'),
        Row(
          children: [
            Expanded(
              child: StatTile(
                icon: icons.walk,
                value: formatNumber(app.weekSteps),
                label: 'Total steps',
                color: scheme.primary,
                containerColor: scheme.primaryContainer,
                onContainerColor: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatTile(
                icon: icons.chart,
                value: formatNumber(bestDay),
                label: 'Best day',
                color: scheme.tertiary,
                containerColor: scheme.tertiaryContainer,
                onContainerColor: scheme.onTertiaryContainer,
              ),
            ),
          ],
        ),
        const SectionHeader('How points work'),
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              ListTile(
                leading: Icon(icons.walk, color: scheme.primary),
                title: Text('1 point per ${engine.stepsPerPoint} steps'),
              ),
              const Divider(height: 1, indent: 64),
              ListTile(
                leading: Icon(icons.flag, color: scheme.primary),
                title: Text('+${engine.goalBonus} for hitting your daily goal'),
              ),
              const Divider(height: 1, indent: 64),
              ListTile(
                leading: Icon(icons.streak, color: brand.streak),
                title: Text(
                  '+${engine.streakBonusPerDay} per streak day '
                  '(up to +${engine.maxStreakBonus})',
                ),
              ),
            ],
          ),
        ),
        const SectionHeader('Appearance'),
        ValueListenableBuilder<AppSettings>(
          valueListenable: app.settings,
          builder: (context, settings, _) => AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Theme', style: theme.textTheme.titleSmallEmphasized),
                const SizedBox(height: 8),
                AdaptiveSegmented<ThemeMode>(
                  segments: const {
                    ThemeMode.system: 'System',
                    ThemeMode.light: 'Light',
                    ThemeMode.dark: 'Dark',
                  },
                  selected: settings.themeMode,
                  onChanged: app.setThemeMode,
                ),
                const SizedBox(height: 20),
                Text('Colors', style: theme.textTheme.titleSmallEmphasized),
                const SizedBox(height: 12),
                PalettePicker(
                  selected: settings.palette,
                  onChanged: app.setPalette,
                ),
                const SizedBox(height: 20),
                Text('Design', style: theme.textTheme.titleSmallEmphasized),
                const SizedBox(height: 8),
                AdaptiveSegmented<PlatformStyle>(
                  segments: const {
                    PlatformStyle.cupertino: 'iOS',
                    PlatformStyle.material: 'Android',
                    PlatformStyle.auto: 'Device',
                  },
                  selected: settings.style,
                  onChanged: app.setPlatformStyle,
                ),
                const SizedBox(height: 8),
                Text(
                  'iOS Liquid Glass is the standard look. Switch to Android to '
                  'compare Material 3 Expressive, or Device to follow your phone.',
                  style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
        if (SessionScope.maybeOf(context) case final session? when session.canSwitchMode) ...[
          const SectionHeader('Presentation'),
          _PresentationCard(session: session),
        ],
        const SizedBox(height: 28),
        Center(
          child: Text(
            'WalkQuest v1.0.0',
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

/// live tracking vs demo data, and a clean reset before presenting
class _PresentationCard extends StatelessWidget {
  const _PresentationCard({required this.session});

  final AppSession session;

  Future<void> _reset(BuildContext context) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Reset your data?',
      message: 'This clears your saved steps, points and reward codes on this '
          'phone. Live tracking starts again from 0.',
      confirmLabel: 'Reset',
    );
    if (!ok || !context.mounted) return;
    await session.resetLiveData();
    if (context.mounted) showToast(context, 'Your data was reset.');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final demo = session.isDemo;

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Demo data',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              demo
                  ? 'Simulated steps and two weeks of sample history. '
                      'Turn off to count your real steps.'
                  : "Counting real steps with your phone's sensor. "
                      'Turn on for simulated steps and sample history.',
            ),
            value: demo,
            onChanged: (value) {
              session.setDemoMode(value);
              showToast(context, value ? 'Demo data on' : 'Live tracking on');
            },
          ),
          if (!demo)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => _reset(context),
                style: TextButton.styleFrom(foregroundColor: scheme.error),
                child: const Text('Reset my data'),
              ),
            ),
        ],
      ),
    );
  }
}
