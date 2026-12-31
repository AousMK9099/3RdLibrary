import 'package:flutter/material.dart';
import '../strings/strings.dart';
import '../screens/books/add_book_page.dart';
import '../screens/books/books_page.dart';
import '../screens/home/home_page.dart';
import '../screens/orders/orders_page.dart';
import '../screens/profile/profile_page.dart';
import '../screens/reports/reports_page.dart';
import '../screens/search/search_page.dart';
import '../widgets/widgets.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;

  Widget _titled(String key, Widget child, {List<Widget> actions = const []}) =>
      Column(children: [
        PageTitle(context.tr(key), actions: actions),
        Expanded(child: child),
      ]);

  @override
  Widget build(BuildContext context) {
    const items = [
      ('home', Icons.home_outlined),
      ('books', Icons.menu_book_outlined),
      ('orders', Icons.local_shipping_outlined),
      ('reports', Icons.bar_chart),
      ('search_tab', Icons.search),
      ('profile', Icons.person_outline),
    ];
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            extended: MediaQuery.sizeOf(context).width >= 1000,
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: [
              for (final (key, icon) in items)
                NavigationRailDestination(
                    icon: Icon(icon), label: Text(context.tr(key))),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: IndexedStack(
                  index: _index,
                  children: [
                    const HomePage(),
                    _titled('books', const BooksPage(), actions: [
                      FilledButton.icon(
                        onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const AddBookPage())),
                        icon: const Icon(Icons.add),
                        label: Text(context.tr('add_book')),
                      ),
                    ]),
                    _titled('orders', const OrdersPage()),
                    _titled('reports', const ReportsPage()),
                    const SearchPage(),
                    const ProfilePage(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
