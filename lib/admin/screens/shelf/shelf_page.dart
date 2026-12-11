import 'package:flutter/material.dart';
import '../../strings/strings.dart';
import '../books/add_book_page.dart';
import '../books/books_page.dart';
import '../orders/orders_page.dart';
import '../../widgets/widgets.dart';

// Two big tiles: manage books + manage orderss.
class ShelfPage extends StatelessWidget {
  const ShelfPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        PageTitle(context.tr('shelf')),
        _Tile(
          icon: Icons.menu_book,
          title: context.tr('books'),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (ctx) => Scaffold(
                appBar: AppBar(title: Text(ctx.tr('books'))),
                body: const BooksPage(),
                floatingActionButton: FloatingActionButton.extended(
                  onPressed: () => Navigator.push(ctx,
                      MaterialPageRoute(builder: (_) => const AddBookPage())),
                  icon: const Icon(Icons.add),
                  label: Text(ctx.tr('add_book')),
                ),
              ),
            ),
          ),
        ),
        _Tile(
          icon: Icons.local_shipping,
          title: context.tr('orders'),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (ctx) => Scaffold(
                appBar: AppBar(title: Text(ctx.tr('orders'))),
                body: const OrdersPage(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  const _Tile({required this.icon, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      child: Material(
        color: scheme.onSurface.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
        child: ListTile(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          leading: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
                color: scheme.onSurface, borderRadius: BorderRadius.circular(6)),
            child: Icon(icon, size: 18, color: scheme.surface),
          ),
          title: Text(title),
          trailing: const Icon(Icons.play_arrow),
          onTap: onTap,
        ),
      ),
    );
  }
}
