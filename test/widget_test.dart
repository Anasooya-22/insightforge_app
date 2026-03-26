// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:insightforge_respondent/main.dart';
import 'package:insightforge_respondent/services/auth_provider.dart';

class _FakeAuthProvider extends AuthProvider {
  @override
  Future<bool> checkAuth() async {
    await Future<void>.delayed(Duration.zero);
    return false;
  }
}

void main() {
  testWidgets('App loads', (WidgetTester tester) async {
    // Build the app and trigger a frame with a fake auth provider to avoid plugin calls.
    await tester.pumpWidget(
      ChangeNotifierProvider<AuthProvider>(
        create: (_) => _FakeAuthProvider(),
        child: const InsightForgeApp(),
      ),
    );

    // Verify initial auth gate is showing a progress indicator.
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Wait for async auth check to finish, then login screen appears.
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });
}
