import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_icons.dart';
import 'glass.dart';
import 'platform.dart';
import 'typography.dart';

/// a scrolling page with a big bold left aligned title. on Android it's the
/// M3 large top app bar that collapses when you scroll, on iOS the large
/// title sits in the content with a glass toolbar on top and as content
/// scrolls under it a blur fades in (the scroll edge effect) and a small
/// centered title shows up, buttons get grouped into one glass capsule.
/// content is centered with a max width on tablets/landscape and padded so
/// nothing hides behind the system bars or the floating tab bar
class AppPage extends StatefulWidget {
  const AppPage({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.actions = const [],
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;

  /// small icon buttons / badges shown in the top bar
  final List<Widget> actions;

  static const double maxContentWidth = 720;

  @override
  State<AppPage> createState() => _AppPageState();
}

class _AppPageState extends State<AppPage> {
  final ScrollController _scroll = ScrollController();

  /// 0 → content at the top, 1 → large title scrolled away
  final ValueNotifier<double> _scrolled = ValueNotifier(0);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final value = (_scroll.offset / 48).clamp(0.0, 1.0);
      if (value != _scrolled.value) _scrolled.value = value;
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _scrolled.dispose();
    super.dispose();
  }

  List<Widget> get _body => [
        if (widget.subtitle != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              widget.subtitle!,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
        ...widget.children,
      ];

  double _side(double width) =>
      math.max(16, (width - AppPage.maxContentWidth) / 2);

  @override
  Widget build(BuildContext context) =>
      context.isCupertino ? _buildCupertino(context) : _buildMaterial(context);

  Widget _buildMaterial(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final side = _side(constraints.maxWidth);
          return CustomScrollView(
            controller: _scroll,
            slivers: [
              SliverAppBar.large(
                title: Text(
                  widget.title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                actions: [...widget.actions, const SizedBox(width: 8)],
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(side, 0, side, 24 + bottom),
                sliver: SliverList(delegate: SliverChildListDelegate(_body)),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCupertino(BuildContext context) {
    final theme = Theme.of(context);
    final padding = MediaQuery.paddingOf(context);
    final dark = theme.brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: LayoutBuilder(
          builder: (context, constraints) {
            final side = _side(constraints.maxWidth);
            return Stack(
              children: [
                CustomScrollView(
                  controller: _scroll,
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(side, padding.top + 56, side, 8),
                        child: Text(
                          widget.title,
                          style: theme.textTheme.headlineLargeEmphasized,
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(side, 4, side, 24 + padding.bottom),
                      sliver: SliverList(delegate: SliverChildListDelegate(_body)),
                    ),
                  ],
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: _GlassToolbar(
                    scrolled: _scrolled,
                    title: widget.title,
                    actions: widget.actions,
                    topInset: padding.top,
                    side: side - 8,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _GlassToolbar extends StatelessWidget {
  const _GlassToolbar({
    required this.scrolled,
    required this.title,
    required this.actions,
    required this.topInset,
    required this.side,
  });

  final ValueNotifier<double> scrolled;
  final String title;
  final List<Widget> actions;
  final double topInset;
  final double side;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canPop = Navigator.of(context).canPop();
    final opaque = MediaQuery.highContrastOf(context);

    return ValueListenableBuilder<double>(
      valueListenable: scrolled,
      builder: (context, progress, _) {
        return SizedBox(
          height: topInset + 52,
          child: Stack(
            children: [
              // scroll edge effect, not glass, just blur +
              // tint as content scrolls underneath, fully
              // opaque when Increase Contrast is on
              Positioned.fill(
                child: IgnorePointer(
                  child: Opacity(
                    opacity: progress,
                    child: ClipRect(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                        child: ColoredBox(
                          color: theme.colorScheme.surface
                              .withValues(alpha: opaque ? 1 : 0.72),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: side,
                right: side,
                bottom: 4,
                height: 44,
                child: Row(
                  children: [
                    if (canPop)
                      GlassIconButton(
                        tooltip: 'Back',
                        icon: AppIcons.of(context).back,
                        onPressed: () => Navigator.of(context).maybePop(),
                      )
                    else
                      const SizedBox(width: 44),
                    Expanded(
                      child: Opacity(
                        opacity: progress,
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMediumEmphasized,
                        ),
                      ),
                    ),
                    if (actions.isEmpty)
                      const SizedBox(width: 44)
                    else
                      // one glass capsule for all actions (grouped glass)
                      Glass(
                        capsule: true,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: actions,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
