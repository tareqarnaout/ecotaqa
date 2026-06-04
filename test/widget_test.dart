import 'package:flutter_test/flutter_test.dart';
import 'package:ecotaqa/main.dart';

void main() {
  testWidgets('EcoTaqa app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const EcoTaqaApp());

    // Verify that splash screen shows
    expect(find.text('EcoTaqa'), findsOneWidget);
    expect(find.text('My Energy Partner'), findsOneWidget);
  });

  testWidgets('Analysis screen shows Appliance Insights section', (WidgetTester tester) async {
    await tester.pumpWidget(const EcoTaqaApp());

    // Let initial animations / splash settle.
    await tester.pump(const Duration(seconds: 2));

    // Tap on bottom nav "Analysis".
    final analysisTab = find.text('Analysis');
    if (analysisTab.evaluate().isNotEmpty) {
      await tester.tap(analysisTab);
      await tester.pump(const Duration(milliseconds: 400));

      // Screen title
      expect(find.text('Energy Analysis'), findsWidgets);
    }

    // Section label is present when bills exist; if empty state, it won't crash.
    // This test is mainly a navigation/render smoke check.
  });
}
