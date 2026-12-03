import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import 'platform.dart';

/// picks a spring from the current [AppMotion] scheme like `(m) =>
/// m.fastSpatial`, widgets never hardcode spring values
typedef SpringToken = SpringDescription Function(AppMotion motion);

/// spring motion tokens. every animation in the app is a spring, never a
/// fixed duration tween, so if an animation gets interrupted it just
/// retargets from its current velocity. spatial springs (position, size,
/// scale, shape) can overshoot a bit and you pick the speed by element
/// size, fast for buttons/toggles, default for cards/sheets, slow for full
/// screen. effects springs (color, opacity) are critically damped so they
/// never overshoot and alpha never bounces past 100%
@immutable
class AppMotion {
  const AppMotion._({
    required this.fastSpatial,
    required this.defaultSpatial,
    required this.slowSpatial,
    required this.fastEffects,
    required this.defaultEffects,
    required this.slowEffects,
    required this.reduced,
  });

  final SpringDescription fastSpatial;
  final SpringDescription defaultSpatial;
  final SpringDescription slowSpatial;
  final SpringDescription fastEffects;
  final SpringDescription defaultEffects;
  final SpringDescription slowEffects;

  /// true when the user asked for reduced motion: springs jump to the end
  final bool reduced;

  static SpringDescription _spring(double stiffness, double dampingRatio) =>
      SpringDescription.withDampingRatio(
        mass: 1,
        stiffness: stiffness,
        ratio: dampingRatio,
      );

  /// Material 3 Expressive motion scheme (Android)
  static final AppMotion expressive = AppMotion._(
    fastSpatial: _spring(800, 0.6),
    defaultSpatial: _spring(380, 0.8),
    slowSpatial: _spring(200, 0.8),
    fastEffects: _spring(3800, 1),
    defaultEffects: _spring(1600, 1),
    slowEffects: _spring(800, 1),
    reduced: false,
  );

  /// iOS: smooth, gel-like springs with only a hint of bounce
  static final AppMotion cupertino = AppMotion._(
    fastSpatial: _spring(600, 0.82),
    defaultSpatial: _spring(300, 0.86),
    slowSpatial: _spring(170, 0.9),
    fastEffects: _spring(3800, 1),
    defaultEffects: _spring(1600, 1),
    slowEffects: _spring(800, 1),
    reduced: false,
  );

  /// "Remove animations" (Android) / "Reduce Motion" (iOS)
  static final AppMotion reducedMotion = AppMotion._(
    fastSpatial: _spring(3800, 1),
    defaultSpatial: _spring(3800, 1),
    slowSpatial: _spring(3800, 1),
    fastEffects: _spring(3800, 1),
    defaultEffects: _spring(3800, 1),
    slowEffects: _spring(3800, 1),
    reduced: true,
  );

  static AppMotion of(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context) ||
        WidgetsBinding
            .instance.platformDispatcher.accessibilityFeatures.reduceMotion;
    if (reduce) return reducedMotion;
    return context.isCupertino ? cupertino : expressive;
  }
}

/// animates a number with a spring whenever [value] changes and rebuilds
/// with the current animated value, interrupting it mid flight keeps the
/// velocity so nothing jumps, with reduced motion it just snaps
class SpringBuilder extends StatefulWidget {
  const SpringBuilder({
    super.key,
    required this.value,
    required this.spring,
    required this.builder,
    this.initialValue,
    this.child,
  });

  final double value;
  final SpringToken spring;

  /// if set, animates from this value to [value] when first shown
  final double? initialValue;
  final Widget Function(BuildContext context, double value, Widget? child)
      builder;
  final Widget? child;

  @override
  State<SpringBuilder> createState() => _SpringBuilderState();
}

class _SpringBuilderState extends State<SpringBuilder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController.unbounded(
    vsync: this,
    value: widget.initialValue ?? widget.value,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      if (widget.initialValue != null) _animateTo(widget.value);
    }
  }

  @override
  void didUpdateWidget(SpringBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) _animateTo(widget.value);
  }

  void _animateTo(double target) {
    final motion = AppMotion.of(context);
    if (motion.reduced) {
      _controller.value = target;
      return;
    }
    _controller.animateWith(SpringSimulation(
      widget.spring(motion),
      _controller.value,
      target,
      _controller.velocity,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) =>
          widget.builder(context, _controller.value, child),
    );
  }
}

/// shrinks its child a little while pressed (fast spatial spring) so
/// tappable cards feel physical, taps still go through to the child (e.g.
/// an InkWell)
class PressableScale extends StatefulWidget {
  const PressableScale({super.key, required this.child, this.pressedScale = 0.97});

  final Widget child;
  final double pressedScale;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _set(bool pressed) {
    if (_pressed != pressed) setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: SpringBuilder(
        value: _pressed ? widget.pressedScale : 1,
        spring: (m) => m.fastSpatial,
        child: widget.child,
        builder: (context, scale, child) =>
            Transform.scale(scale: scale, child: child),
      ),
    );
  }
}
