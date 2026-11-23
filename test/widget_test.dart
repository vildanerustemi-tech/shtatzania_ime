import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shtatzania_ime_new/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    // Providing default values for required parameters to satisfy the analyzer.
    await tester.pumpWidget(const PregnancyApp(
      isFirstLaunch: false,
      languageSelected: true,
    ));

    // Basic check to see if the app starts
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
