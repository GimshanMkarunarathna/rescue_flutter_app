import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Use a relative import to avoid package name issues
import '../lib/main.dart'; 

void main() {
  testWidgets('Rescue app smoke test', (WidgetTester tester) async {
    // 1. Build our app and trigger a frame.
    // Changed 'RescueApp' to 'MyApp' to match your main.dart
    await tester.pumpWidget(const MyApp());

    // 2. Verify that onboarding text exists (since it's the home screen)
    // We check for "Rescue" instead of a counter '0'
    expect(find.text('Welcome to Rescue'), findsOneWidget);
    
    // 3. Verify that the 'Next' or 'Get Started' button is present
    expect(find.byType(ElevatedButton), findsOneWidget);
  });
}