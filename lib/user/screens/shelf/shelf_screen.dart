import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import '../../widgets/shelf_list_tile.dart';

class ShelfScreen extends StatelessWidget {
  const ShelfScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Column(
          children: [
            ShelfListTile(
              leadingIcon: Icons.menu_book,
              name: strings.text('My Books'),
              onTap: () => _openDestination(
                context,
                strings.text('My Books'),
              ),
            ),
            const SizedBox(height: 6),
            ShelfListTile(
              leadingIcon: Icons.notifications,
              name: strings.text('Orders'),
              onTap: () => _openDestination(context, strings.text('Orders')),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openDestination(BuildContext context, String name) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          appBar: AppBar(title: Text(name)),
          body: Center(child: Text(name)),
        ),
      ),
    );
  }
}
