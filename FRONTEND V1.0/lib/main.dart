import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/app_state.dart';
import 'admin/strings/strings.dart';
import 'admin/screens/auth/login_page.dart';
import 'admin/layouts/admin_shell.dart';

void main() => runApp(const AdminApp());

class AdminApp extends StatefulWidget {
  const AdminApp({super.key});

  @override
  State<AdminApp> createState() => _AdminAppState();
}

class _AdminAppState extends State<AdminApp> {
  final AppState _state = AppState();

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: Builder(builder: (context) {
        final s = AppScope.of(context);
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: context.tr('app_title'),
          locale: s.locale, // switching to arabic to right
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          themeMode: s.themeMode,
          theme: ThemeData(
              useMaterial3: true, colorSchemeSeed: const Color(0xFF6750A4)),
          darkTheme: ThemeData(
              useMaterial3: true,
              brightness: Brightness.dark,
              colorSchemeSeed: const Color(0xFF6750A4)),
          home: s.loggedIn ? const AdminShell() : const LoginPage(),
        );
      }),
    );
  }
}
