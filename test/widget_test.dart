import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shtatzania_ime_new/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const PregnancyApp());

    // Basic check to see if the app starts
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
