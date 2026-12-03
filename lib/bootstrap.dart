import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/state/app_state.dart';
import 'core/state/settings_store.dart';
import 'data/repositories/in_memory_repository.dart';
import 'data/repositories/persistent_repository.dart';
import 'data/seed/seed_data.dart';
import 'services/step_tracking/pedometer_step_source.dart';
import 'services/step_tracking/simulated_step_source.dart';

/// always start in demo mode with fake steps and demo history, mainly for
/// presentation builds: flutter build apk --dart-define=WALKQUEST_DEMO=true
const bool forceDemoMode = bool.fromEnvironment('WALKQUEST_DEMO');

bool get isPhone =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

/// Material You wallpaper colors, Android 12+ only, older versions just
/// fall back to the brand palette on their own
bool get useDynamicColor =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

AppState createDemoState() => AppState(
      repository: InMemoryRepository.seeded(),
      stepSource: SimulatedStepSource(),
    );

/// owns the current [AppState] and can swap it out at runtime. live mode is
/// for phones, real step counter and everything saved on the phone, demo
/// mode is simulated steps plus two weeks of sample history which is handy
/// for presentations, you switch it in Profile → Presentation. web and
/// desktop are always in demo mode
class AppSession extends ChangeNotifier {
  AppSession._(SharedPreferences? prefs, bool isDemo)
      : _prefs = prefs,
        _settingsStore = prefs == null ? null : SettingsStore(prefs),
        _isDemo = isDemo,
        _state = _build(prefs, isDemo) {
    if (_settingsStore case final store?) _state.settings.value = store.load();
    _saveSettingsOf(_state);
    _state.init();
  }

  static const _demoKey = 'wq.demoMode';

  static Future<AppSession> start() async {
    final prefs = isPhone ? await SharedPreferences.getInstance() : null;
    final demo = prefs == null || forceDemoMode || (prefs.getBool(_demoKey) ?? false);
    return AppSession._(prefs, demo);
  }

  final SharedPreferences? _prefs;
  final SettingsStore? _settingsStore;
  bool _isDemo;
  AppState _state;

  AppState get state => _state;
  bool get isDemo => _isDemo;

  /// live tracking needs a phone (and isn't forced off by the build)
  bool get canSwitchMode => _prefs != null && !forceDemoMode;

  static AppState _build(SharedPreferences? prefs, bool demo) {
    if (demo || prefs == null) return createDemoState();
    final seed = SeedData.build(DateTime.now(), includeDemoSteps: false);
    return AppState(
      repository: PersistentRepository(InMemoryRepository(seed), prefs),
      stepSource: PedometerStepSource(prefs),
    );
  }

  Future<void> setDemoMode(bool demo) async {
    final prefs = _prefs;
    if (prefs == null || demo == _isDemo) return;
    await prefs.setBool(_demoKey, demo);
    _isDemo = demo;
    _replaceState();
  }

  /// clears the steps, points and reward codes saved on the phone plus
  /// the step counter baseline so live mode starts fresh from 0
  Future<void> resetLiveData() async {
    final prefs = _prefs;
    if (prefs == null) return;
    final keys = prefs.getKeys().where((k) => k.startsWith('wq.') && k != _demoKey);
    for (final key in keys.toList()) {
      await prefs.remove(key);
    }
    _replaceState();
  }

  void _replaceState() {
    final old = _state;
    final next = _build(_prefs, _isDemo);
    next.settings.value = old.settings.value; // keep theme / design preview
    _saveSettingsOf(next);
    next.init();
    _state = next;
    notifyListeners();
    // dispose after the UI has switched to the new state
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  /// writes the appearance settings to the phone every time they change
  void _saveSettingsOf(AppState state) {
    final store = _settingsStore;
    if (store == null) return;
    state.settings.addListener(() => store.save(state.settings.value));
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }
}

/// gives screens access to the [AppSession] (null in tests)
class SessionScope extends InheritedWidget {
  const SessionScope({super.key, required this.session, required super.child});

  final AppSession session;

  static AppSession? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SessionScope>()?.session;

  @override
  bool updateShouldNotify(SessionScope oldWidget) => true;
}
