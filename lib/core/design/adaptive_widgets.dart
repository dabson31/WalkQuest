import 'dart:ui' show lerpDouble;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'glass.dart';
import 'motion.dart';
import 'platform.dart';
import 'shapes.dart';

// -----------------------------------------------------------------------------
// cards
// -----------------------------------------------------------------------------

/// how much a card stands out, vary it per content type instead of using
/// the same card everywhere
enum CardTone {
  /// default grouped card (surfaceContainerLow)
  standard,

  /// quiet: outlined on Android, grouped card on iOS
  outlined,

  /// the one card a screen is about, same neutral surface, a little more
  /// room and a bigger radius, the content inside carries the color
  hero,
}

/// content-layer card, always opaque (never glass)
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.tone = CardTone.standard,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.onTap,
  });

  final Widget child;
  final CardTone tone;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ios = context.isCupertino;
    final highContrast = MediaQuery.highContrastOf(context);

    final background = color ??
        switch (tone) {
          CardTone.hero => scheme.surfaceContainerLow,
          CardTone.outlined => ios ? scheme.surfaceContainerLow : scheme.surface,
          CardTone.standard => scheme.surfaceContainerLow,
        };
    final outlined = highContrast || (!ios && tone == CardTone.outlined);
    final side = outlined
        ? BorderSide(color: highContrast ? scheme.outline : scheme.outlineVariant)
        : BorderSide.none;

    final content = Padding(padding: padding, child: child);
    final card = Material(
      color: background,
      shape: AppShapes.card(context, hero: tone == CardTone.hero, side: side),
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
    return onTap == null ? card : PressableScale(child: card);
  }
}

// -----------------------------------------------------------------------------
// section header
// -----------------------------------------------------------------------------

/// title above a group of cards, sentence case on Android, title case on iOS
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.trailing});

  final String title;
  final Widget? trailing;

  static const _small = {'a', 'an', 'and', 'of', 'the', 'in', 'on', 'for', 'to', 'with'};

  static String _titleCase(String s) {
    final words = s.split(' ');
    return [
      for (var i = 0; i < words.length; i++)
        (i > 0 && _small.contains(words[i].toLowerCase())) || words[i].isEmpty
            ? words[i]
            : words[i][0].toUpperCase() + words[i].substring(1),
    ].join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ios = context.isCupertino;
    return Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                ios ? _titleCase(title) : title,
                style: (ios ? theme.textTheme.titleLarge : theme.textTheme.titleMedium)
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// segmented choice
// -----------------------------------------------------------------------------

/// a single choice among a few options, on Android it's the M3 Expressive
/// connected button group where the selected button morphs into a full pill
/// with a spring, on iOS it's the native style sliding segmented control
class AdaptiveSegmented<T extends Object> extends StatelessWidget {
  const AdaptiveSegmented({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
  });

  final Map<T, String> segments;
  final T? selected;
  final ValueChanged<T> onChanged;

  void _select(T value) {
    if (value == selected) return;
    HapticFeedback.selectionClick();
    onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    if (context.isCupertino) {
      return SizedBox(
        width: double.infinity,
        child: CupertinoSlidingSegmentedControl<T>(
          groupValue: selected,
          children: {
            for (final e in segments.entries)
              e.key: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(e.value, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
          },
          onValueChanged: (value) {
            if (value != null) _select(value);
          },
        ),
      );
    }

    final entries = segments.entries.toList();
    return Row(
      children: [
        for (var i = 0; i < entries.length; i++) ...[
          if (i > 0) const SizedBox(width: 2),
          Expanded(
            child: _GroupButton(
              label: entries[i].value,
              selected: entries[i].key == selected,
              first: i == 0,
              last: i == entries.length - 1,
              onTap: () => _select(entries[i].key),
            ),
          ),
        ],
      ],
    );
  }
}

class _GroupButton extends StatelessWidget {
  const _GroupButton({
    required this.label,
    required this.selected,
    required this.first,
    required this.last,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool first;
  final bool last;
  final VoidCallback onTap;

  static const double _height = 48;
  static const double _inner = 8;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      child: SpringBuilder(
        // shape morph: spatial spring
        value: selected ? 1 : 0,
        spring: (m) => m.fastSpatial,
        builder: (context, shapeT, _) => SpringBuilder(
          // color: effects spring (never overshoots)
          value: selected ? 1 : 0,
          spring: (m) => m.fastEffects,
          builder: (context, colorT, _) {
            final t = shapeT.clamp(0.0, 1.2);
            final full = _height / 2;
            final innerRadius = lerpDouble(_inner, full, t.clamp(0.0, 1.0))!;
            final left = Radius.circular(first ? full : innerRadius);
            final right = Radius.circular(last ? full : innerRadius);
            final c = colorT.clamp(0.0, 1.0);
            return Material(
              color: Color.lerp(scheme.surfaceContainerHighest, scheme.primary, c),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.horizontal(left: left, right: right),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: SizedBox(
                  height: _height,
                  child: Center(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w500,
                            color: Color.lerp(
                              scheme.onSurfaceVariant,
                              scheme.onPrimary,
                              c,
                            ),
                          ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// sheets, dialogs, toasts
// -----------------------------------------------------------------------------

/// bottom sheet for short forms and results, Android gets the M3 modal
/// sheet with a drag handle and iOS gets a half sheet inset from the screen
/// edges with a bigger corner radius, on glass
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  HapticFeedback.lightImpact();
  if (!context.isCupertino) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          0,
          24,
          24 + MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: builder(sheetContext),
      ),
    );
  }

  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    builder: (sheetContext) {
      final insets = MediaQuery.viewInsetsOf(sheetContext).bottom;
      final bottomSafe = MediaQuery.paddingOf(sheetContext).bottom;
      return Padding(
        padding: EdgeInsets.fromLTRB(8, 0, 8, 8 + insets),
        child: Glass(
          radius: 38,
          strong: true,
          child: Padding(
            padding: EdgeInsets.fromLTRB(24, 8, 24, 20 + (insets > 0 ? 0 : bottomSafe)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Theme.of(sheetContext).colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                builder(sheetContext),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// yes/No confirmation: Cupertino alert on iOS, M3 dialog on Android
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
}) async {
  final ios = context.isCupertino;
  Widget action(BuildContext ctx, String label, bool value, {bool primary = false}) {
    void pop() => Navigator.of(ctx).pop(value);
    return ios
        ? CupertinoDialogAction(isDefaultAction: primary, onPressed: pop, child: Text(label))
        : TextButton(onPressed: pop, child: Text(label));
  }

  final result = await showAdaptiveDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog.adaptive(
      title: Text(title),
      content: Text(message),
      actions: [
        action(ctx, 'Cancel', false),
        action(ctx, confirmLabel, true, primary: true),
      ],
    ),
  );
  return result ?? false;
}

/// short message at the bottom, on iOS it sits above the floating tab bar
void showToast(BuildContext context, String message) {
  final ios = context.isCupertino;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        margin: ios ? const EdgeInsets.fromLTRB(24, 0, 24, 96) : null,
      ),
    );
}
