import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:library_frontend/user/layouts/main_layout.dart';

void main() {
  testWidgets('dark mode preference updates the active navigation route', (
    tester,
  ) async {
    await tester.pumpWidget(const _SettingsHarness());
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    final darkModeSwitch = find.byType(SwitchListTile);
    expect(tester.widget<SwitchListTile>(darkModeSwitch).value, isFalse);

    await tester.tap(darkModeSwitch);
    await tester.pumpAndSettle();

    expect(tester.widget<SwitchListTile>(darkModeSwitch).value, isTrue);
  });

  testWidgets('language picker marks the currently active locale', (
    tester,
  ) async {
    await tester.pumpWidget(const _SettingsHarness());
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Arabic'));
    await tester.pumpAndSettle();

    expect(find.text('العربية'), findsOneWidget);
    await tester.tap(find.text('اللغة'));
    await tester.pumpAndSettle();

    final arabicOption = find.ancestor(
      of: find.text('العربية'),
      matching: find.byType(ListTile),
    );
    final englishOption = find.ancestor(
      of: find.text('الإنجليزية'),
      matching: find.byType(ListTile),
    );
    expect(
      find.descendant(
        of: arabicOption,
        matching: find.byIcon(Icons.check),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: englishOption,
        matching: find.byIcon(Icons.check),
      ),
      findsNothing,
    );
  });
}

class _SettingsHarness extends StatefulWidget {
  const _SettingsHarness();

  @override
  State<_SettingsHarness> createState() => _SettingsHarnessState();
}

class _SettingsHarnessState extends State<_SettingsHarness> {
  ThemeMode _themeMode = ThemeMode.light;
  Locale _locale = const Locale('en');

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: _themeMode,
      locale: _locale,
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: MainLayout(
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
