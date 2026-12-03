import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walkquest/app.dart';
import 'package:walkquest/core/design/glass_tab_bar.dart';

void main() {
  testWidgets('app opens on Today in the iOS look and can switch tabs', (tester) async {
    // phone sized screen, the default 800x600 test window is tablet width
    // so iOS would show the glass sidebar instead of the tab bar
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const WalkQuestApp());

    expect(find.text('Start walk'), findsOneWidget);
    expect(find.byType(GlassTabBar), findsOneWidget);

    Finder tab(IconData icon) =>
        find.descendant(of: find.byType(GlassTabBar), matching: find.byIcon(icon));

    await tester.tap(tab(CupertinoIcons.rosette));
    await tester.pumpAndSettle();
    // section headers are title case on iOS ("Monthly Public Tournament")
    expect(
      find.textContaining(RegExp('monthly public tournament', caseSensitive: false)),
      findsOneWidget,
    );

    await tester.tap(tab(CupertinoIcons.gift));
    await tester.pumpAndSettle();
    expect(find.text('Catalog'), findsOneWidget);
  });
}
