import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../l10n/app_strings.dart';
import '../screens/home/home_screen.dart';
import '../screens/search/search_screen.dart';
import '../screens/wishlist/wishlist_screen.dart';
import '../screens/shelf/shelf_screen.dart';
import '../screens/profile/profile_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({
    super.key,
    required this.isDarkMode,
    required this.locale,
    required this.onThemeModeChanged,
    required this.onLocaleChanged,
  });

  final bool isDarkMode;
  final Locale locale;
  final ValueChanged<bool> onThemeModeChanged;
  final ValueChanged<Locale> onLocaleChanged;

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int currentIndex = 2;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final isDark = app.isDark;
    final locale = app.locale;
    final strings = AppStrings.of(context);
    final titles = ['Search', 'Shelf', 'Home', 'Wishlist', 'Profile'];
    final pages = [
      const SearchScreen(),
      const ShelfScreen(),
      const HomeScreen(),
      const WishlistScreen(),
      ProfileScreen(
        isDarkMode: isDark,
        locale: locale,
        onThemeModeChanged: app.setDark,
        onLocaleChanged: (l) => app.setLanguage(l.languageCode),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.text(titles[currentIndex])),
        titleTextStyle: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.bold,
          color: isDark ? Colors.white : Colors.black,
        ),
      ),

      body: IndexedStack(index: currentIndex, children: pages),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,

        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },

        type: BottomNavigationBarType.fixed,

        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            activeIcon: Icon(Icons.search),
            label: strings.text('Search'),
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_outlined),
            activeIcon: Icon(Icons.menu_book),
            label: strings.text('Shelf'),
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: strings.text('Home'),
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.star_border_rounded),
            activeIcon: Icon(Icons.star_rounded),
            label: strings.text('Wishlist'),
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: strings.text('Profile'),
          ),
        ],
      ),
    );
  }
}
