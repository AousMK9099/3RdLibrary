import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'user/screens/auth/login_screen.dart';

ThemeData _buildAppTheme(Brightness brightness) {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF7042C0),
    brightness: brightness,
  );
  final isDarkMode = brightness == Brightness.dark;

  return ThemeData.from(
    colorScheme: colorScheme,
    useMaterial3: true,
  ).copyWith(
    scaffoldBackgroundColor: isDarkMode
        ? const Color(0xFF17131F)
        : const Color(0xFFF8F5FF),
    appBarTheme: AppBarTheme(
      backgroundColor: isDarkMode
          ? const Color(0xFF17131F)
          : const Color(0xFFF8F5FF),
      foregroundColor: colorScheme.primary,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
  );
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light;
  Locale _locale = const Locale('en');

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Library App',
      theme: _buildAppTheme(Brightness.light),
      darkTheme: _buildAppTheme(Brightness.dark),
      themeMode: _themeMode,
      locale: _locale,
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: LoginScreen(
        isDarkMode: _themeMode == ThemeMode.dark,
        locale: _locale,
        onThemeModeChanged: (isDarkMode) {
          setState(() {
            _themeMode = isDarkMode ? ThemeMode.dark : ThemeMode.light;
          });
        },
        onLocaleChanged: (locale) {
          setState(() {
            _locale = locale;
          });
        },
      ),
    );
  }
}
