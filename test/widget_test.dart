import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walkquest/app.dart';

void main() {
  testWidgets('app opens on Today and can switch tabs', (tester) async {
    await tester.pumpWidget(const WalkQuestApp());

    expect(find.text('Start walk'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.emoji_events_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Monthly public tournament'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.redeem_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Catalog'), findsOneWidget);
  });
}
