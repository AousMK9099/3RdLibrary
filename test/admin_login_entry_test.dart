import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:library_frontend/user/screens/auth/login_screen.dart';

void main() {
  testWidgets('admin login link opens the admin login screen', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(
          isDarkMode: false,
          locale: const Locale('en'),
          onThemeModeChanged: (_) {},
          onLocaleChanged: (_) {},
        ),
      ),
    );

    await tester.tap(find.text('Login as Admin'));
    await tester.pumpAndSettle();
    expect(find.text('Admin Login'), findsOneWidget);
  });
}
