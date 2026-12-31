import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'admin/data/api_app_state.dart';
import 'admin/layouts/admin_shell.dart';
import 'admin/screens/auth/login_page.dart';
import 'core/app_state.dart';

// Web admin. Without API_URL it runs on demo data.
const apiUrl = String.fromEnvironment('API_URL');

void main() => runApp(const AdminApp());

class AdminApp extends StatefulWidget {
  const AdminApp({super.key});
  @override
  State<AdminApp> createState() => _AdminAppState();
}

class _AdminAppState extends State<AdminApp> {
  final AppState state = apiUrl.isEmpty ? AppState() : ApiAppState(apiUrl);

  ThemeData _theme(Brightness b) => ThemeData(
      colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7042C0), brightness: b));

  @override
  Widget build(BuildContext context) {
    final s = state;
    return AppScope(
      state: s,
      child: ListenableBuilder(
        listenable: s,
        builder: (_, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Library Admin',
          scaffoldMessengerKey: s is ApiAppState ? s.messenger : null,
          theme: _theme(Brightness.light),
          darkTheme: _theme(Brightness.dark),
          themeMode: s.themeMode,
          locale: s.locale,
          supportedLocales: const [Locale('en'), Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          // lets the mouse drag the horizontal book rows
          scrollBehavior: const MaterialScrollBehavior()
              .copyWith(dragDevices: PointerDeviceKind.values.toSet()),
          home: s.loggedIn ? const AdminShell() : const LoginPage(),
        ),
      ),
    );
  }
}
