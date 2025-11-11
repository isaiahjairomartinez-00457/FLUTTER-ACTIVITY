// This is a basic Flutter widget test for UnMotivateMe app.

import 'package:flutter_test/flutter_test.dart';

import 'package:unmotivational_app/main.dart';

void main() {
  testWidgets('UnMotivateMe app loads and displays UI', (
    WidgetTester tester,
  ) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const UnMotivateMeApp());

    // Verify that the app title is displayed
    expect(find.text('UnMotivateMe'), findsOneWidget);

    // Verify that the "Demotivate Me" button exists
    expect(find.text('Demotivate Me'), findsOneWidget);

    // Verify that Daily Demotivation title is shown
    expect(find.textContaining('Daily Demotivation'), findsOneWidget);

    // Tap the Demotivate Me button and trigger a frame.
    await tester.tap(find.text('Demotivate Me'));
    await tester.pump();

    // App should still be running after tap
    expect(find.text('UnMotivateMe'), findsOneWidget);
  });
}
