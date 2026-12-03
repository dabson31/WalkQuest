import 'package:flutter/widgets.dart';

import 'app_state.dart';

/// makes [AppState] available to every screen without extra packages, any
/// widget that calls `AppScope.of(context)` rebuilds when state changes
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing above this widget.');
    return scope!.notifier!;
  }
}
