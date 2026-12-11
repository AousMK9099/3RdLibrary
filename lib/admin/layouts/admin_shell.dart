import 'package:flutter/material.dart';
import '../strings/strings.dart';
import '../screens/home/home_page.dart';
import '../screens/profile/profile_page.dart';
import '../screens/reports/reports_page.dart';
import '../screens/search/search_page.dart';
import '../screens/shelf/shelf_page.dart';
import '../widgets/widgets.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 2; //to make it start on Home

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _index,
          children: [
            const SearchPage(),
            const ShelfPage(),
            const HomePage(),
            Column(children: [
              PageTitle(context.tr('reports')),
              const Expanded(child: ReportsPage()),
            ]),
            const ProfilePage(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
              icon: const Icon(Icons.search),
              label: context.tr('search')),
          NavigationDestination(
              icon: const Icon(Icons.auto_stories_outlined),
              selectedIcon: const Icon(Icons.auto_stories),
              label: context.tr('shelf')),
          NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home),
              label: context.tr('home')),
          NavigationDestination(
              icon: const Icon(Icons.bar_chart_outlined),
              selectedIcon: const Icon(Icons.bar_chart),
              label: context.tr('reports')),
          NavigationDestination(
              icon: const Icon(Icons.person_outline),
              selectedIcon: const Icon(Icons.person),
              label: context.tr('profile')),
        ],
      ),
    );
  }
}
