// This is a basic Flutter widget test for the One Word app.

import 'package:flutter_test/flutter_test.dart';
import 'package:one_word/main.dart';

void main() {
  testWidgets('One Word app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const OneWordApp());
    
    // Wait for animations to complete
    await tester.pumpAndSettle();

    // Verify that the word entry screen loads with title
    expect(find.text('Today\'s Word'), findsOneWidget);
    
    // Verify that the text field hint is present
    expect(find.text('enter word'), findsOneWidget);
    
    // Verify that the instruction text is present
    expect(find.text('Tap to enter your word for today'), findsOneWidget);
  });
}