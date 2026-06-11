import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skycast/main.dart';

void main() {
  testWidgets('Splash screen shows app name', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SkyCastApp());

    // Verify that the splash screen shows SkyCast.
    expect(find.text('SkyCast'), findsOneWidget);
  });
}
