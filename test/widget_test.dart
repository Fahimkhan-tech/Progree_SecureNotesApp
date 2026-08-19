// Basic widget tests for the Progree Secure Notes app.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:progree_secure_notes_app/main.dart';

void main() {
  testWidgets('App launches, initializes encrypted storage, and shows the notes list',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SecureNotesApp());

    // Initially shows the loading state while Hive/secure storage init.
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Wait for async init (secure storage + Hive box) to complete.
    await tester.pumpAndSettle();

    // Main screen should now be visible.
    expect(find.text('Secure Notes'), findsOneWidget);
    expect(find.text('New Note'), findsOneWidget);
  });
}
