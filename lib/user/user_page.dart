import 'package:flutter/material.dart';

import '../core/app_state.dart';
import 'screens/auth/login_screen.dart';

class UserPage extends StatelessWidget {
  const UserPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return LoginScreen(
      isDarkMode: state.isDark,
      locale: state.locale,
      onThemeModeChanged: state.setDark,
      onLocaleChanged: (locale) => state.setLanguage(locale.languageCode),
    );
  }
}
