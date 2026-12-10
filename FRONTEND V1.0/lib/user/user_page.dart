import 'package:flutter/material.dart';
import '../core/app_state.dart';
import 'screens/auth/login_screen.dart';

/// Entry point of the user (customer) side of the app.
/// Theme and language are shared with the admin side through [AppState].
class UserPage extends StatelessWidget {
  const UserPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return LoginScreen(
      isDarkMode: s.isDark,
      locale: s.locale,
      onThemeModeChanged: s.setDark,
      onLocaleChanged: (l) => s.setLanguage(l.languageCode),
    );
  }
}
