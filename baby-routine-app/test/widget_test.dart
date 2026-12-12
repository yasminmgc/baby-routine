// Basic smoke test to verify the app widget renders.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:baby_routine_app/app.dart';

void main() {
  testWidgets('App smoke test - renders without crashing',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: App()));

    // The app should render without crashing
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
