// Basic Flutter widget test for AniVision

import 'package:flutter_test/flutter_test.dart';
import 'package:ani_vision/main.dart';

void main() {
  testWidgets('App loads successfully', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const AniVisionApp());

    // Verify that the app loads
    expect(find.text('AniVision'), findsOneWidget);
  });
}
