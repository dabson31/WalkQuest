import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../../core/design/app_icons.dart';
import '../../core/design/glass.dart';
import '../../core/design/glass_tab_bar.dart';
import '../../core/design/platform.dart';
import '../dashboard/dashboard_screen.dart';
import '../leagues/leagues_screen.dart';
import '../rewards/rewards_screen.dart';
import '../tournaments/tournaments_screen.dart';

/// top level navigation, adapted to platform and window size:
///
/// | width      | Android (M3 Expressive)      | iOS (Liquid Glass)            |
/// |------------|------------------------------|-------------------------------|
/// | < 600      | navigation bar (pill)        | floating glass tab bar        |
/// | 600 – 840  | navigation rail              | inset glass sidebar           |
/// | ≥ 840      | extended navigation rail     | inset glass sidebar           |
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  final ValueNotifier<bool> _compactTabBar = ValueNotifier(false);

  static const _screens = <Widget>[
    DashboardScreen(),
    TournamentsScreen(),
    LeaguesScreen(),
    RewardsScreen(),
  ];

  @override
  void dispose() {
    _compactTabBar.dispose();
    super.dispose();
  }

  void _select(int index) {
    if (index == _index) return;
    HapticFeedback.selectionClick();
    setState(() => _index = index);
    _compactTabBar.value = false;
  }

  List<GlassTabItem> _items(AppIcons icons) => [
        GlassTabItem(label: 'Today', icon: icons.today, selectedIcon: icons.todaySelected),
        GlassTabItem(label: 'Compete', icon: icons.compete, selectedIcon: icons.competeSelected),
        GlassTabItem(label: 'Leagues', icon: icons.leagues, selectedIcon: icons.leaguesSelected),
        GlassTabItem(label: 'Rewards', icon: icons.rewards, selectedIcon: icons.rewardsSelected),
      ];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final items = _items(AppIcons.of(context));
    final body = IndexedStack(index: _index, children: _screens);

    if (context.isCupertino) {
      return width >= 600
          ? _cupertinoSidebar(context, items, body)
          : _cupertinoTabs(context, items, body);
    }
    return width >= 600
        ? _materialRail(items, body, extended: width >= 840)
        : _materialBar(items, body);
  }

  // Android ------------------------------------------------------------------

  Widget _materialBar(List<GlassTabItem> items, Widget body) => Scaffold(
        body: body,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _select,
          destinations: [
            for (final i in items)
              NavigationDestination(
                icon: Icon(i.icon),
                selectedIcon: Icon(i.selectedIcon),
                label: i.label,
              ),
          ],
        ),
      );

  Widget _materialRail(List<GlassTabItem> items, Widget body, {required bool extended}) =>
      Scaffold(
        body: Row(
          children: [
            SafeArea(
              right: false,
              child: NavigationRail(
                selectedIndex: _index,
                onDestinationSelected: _select,
                extended: extended,
                labelType: extended
                    ? NavigationRailLabelType.none
                    : NavigationRailLabelType.all,
                groupAlignment: -0.8,
                destinations: [
                  for (final i in items)
                    NavigationRailDestination(
                      icon: Icon(i.icon),
                      selectedIcon: Icon(i.selectedIcon),
                      label: Text(i.label),
                    ),
                ],
              ),
            ),
            Expanded(child: body),
          ],
        ),
      );

  // iOS ----------------------------------------------------------------------

  Widget _cupertinoTabs(BuildContext context, List<GlassTabItem> items, Widget body) {
    final mq = MediaQuery.of(context);
    return Scaffold(
      body: NotificationListener<UserScrollNotification>(
        onNotification: (n) {
          if (n.metrics.axis == Axis.vertical) {
            if (n.direction == ScrollDirection.reverse) _compactTabBar.value = true;
            if (n.direction == ScrollDirection.forward) _compactTabBar.value = false;
          }
          return false;
        },
        child: Stack(
          children: [
            // content scrolls under the glass bar; reserve space at the end
            MediaQuery(
              data: mq.copyWith(
                padding: mq.padding.copyWith(
                  bottom: mq.padding.bottom + GlassTabBar.reservedHeight,
                ),
              ),
              child: body,
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: ValueListenableBuilder<bool>(
                valueListenable: _compactTabBar,
                builder: (context, compact, _) => GlassTabBar(
                  items: items,
                  selectedIndex: _index,
                  onSelected: _select,
                  compact: compact,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cupertinoSidebar(BuildContext context, List<GlassTabItem> items, Widget body) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      body: Row(
        children: [
          SafeArea(
            right: false,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Glass(
                radius: 28,
                child: SizedBox(
                  width: 240,
                  child: ListView(
                    padding: const EdgeInsets.all(10),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 8, 10, 16),
                        child: Text(
                          'WalkQuest',
                          style: theme.textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                      for (var i = 0; i < items.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Material(
                            color: i == _index
                                ? scheme.primary.withValues(alpha: 0.14)
                                : Colors.transparent,
                            shape: RoundedSuperellipseBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: ListTile(
                              selected: i == _index,
                              leading: Icon(
                                i == _index ? items[i].selectedIcon : items[i].icon,
                              ),
                              title: Text(
                                items[i].label,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              onTap: () => _select(i),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}
