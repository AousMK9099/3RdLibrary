import 'package:flutter/material.dart';

import '../cart/cart_state.dart';
import '../l10n/app_strings.dart';
import '../screens/home/home_screen.dart';
import '../screens/cart/cart_screen.dart';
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
  final CartState _cartState = CartState();

  @override
  void dispose() {
    _cartState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final titles = ['Search', 'Shelf', 'Home', 'Wishlist', 'Profile'];
    final pages = [
      const SearchScreen(),
      const ShelfScreen(),
      HomeScreen(onAddToCart: _cartState.addBook),
      const WishlistScreen(),
      ProfileScreen(
        isDarkMode: widget.isDarkMode,
        locale: widget.locale,
        onThemeModeChanged: widget.onThemeModeChanged,
        onLocaleChanged: widget.onLocaleChanged,
      ),
    ];

    return Scaffold(
        appBar: AppBar(
          title: Text(strings.text(titles[currentIndex])),
          titleTextStyle: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
            color: widget.isDarkMode ? Colors.white : Colors.black,
          ),
          actions: [
            AnimatedBuilder(
              animation: _cartState,
              builder: (context, _) => IconButton(
                tooltip: strings.text('My Cart'),
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => CartScreen(cartState: _cartState),
                  ),
                ),
                icon: Badge(
                  isLabelVisible: _cartState.books.isNotEmpty,
                  label: Text('${_cartState.books.length}'),
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
              ),
            ),
          ],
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
              icon: const Icon(Icons.search),
              activeIcon: const Icon(Icons.search),
              label: strings.text('Search'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.menu_book_outlined),
              activeIcon: const Icon(Icons.menu_book),
              label: strings.text('Shelf'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined),
              activeIcon: const Icon(Icons.home),
              label: strings.text('Home'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.star_border_rounded),
              activeIcon: const Icon(Icons.star_rounded),
              label: strings.text('Wishlist'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person_outline),
              activeIcon: const Icon(Icons.person),
              label: strings.text('Profile'),
            ),
          ],
        ),
    );
  }
}
