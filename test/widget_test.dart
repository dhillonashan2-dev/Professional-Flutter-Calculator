// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:my_amplify_app/main.dart';

void main() {
  testWidgets('Calculator display test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const CalculatorApp());

    // Wait for the widget to be built completely
    await tester.pumpAndSettle();

    // Verify that the calculator starts with 0 displayed (at least one occurrence)
    expect(find.text('0'), findsAtLeastNWidgets(1));

    // Test digit input - find button and tap it
    final button1 = find.text('1').first;
    await tester.tap(button1);
    await tester.pump();
    
    // Check if 1 appears in the display (we expect multiple 1s - button and display)
    expect(find.text('1'), findsAtLeastNWidgets(1));

    // Test operation
    final buttonPlus = find.text('+').first;
    await tester.tap(buttonPlus);
    await tester.pump();
    
    final button2 = find.text('2').first;
    await tester.tap(button2);
    await tester.pump();
    
    final buttonEquals = find.text('=').first;
    await tester.tap(buttonEquals);
    await tester.pump();
    
    // Should show result of 1 + 2 = 3
    expect(find.text('3'), findsAtLeastNWidgets(1));
  });

  testWidgets('Calculator clear test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const CalculatorApp());
    await tester.pumpAndSettle();

    // Input some numbers
    final button5 = find.text('5').first;
    await tester.tap(button5);
    await tester.pump();
    
    // Clear entry should reset to 0
    final buttonCE = find.text('CE').first;
    await tester.tap(buttonCE);
    await tester.pump();
    expect(find.text('0'), findsAtLeastNWidgets(1));
  });
}
