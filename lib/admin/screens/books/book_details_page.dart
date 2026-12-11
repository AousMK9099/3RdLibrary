import 'package:flutter/material.dart';
import '../../../core/app_state.dart';
import '../../strings/strings.dart';
import 'add_book_page.dart';

class BookDetailsPage extends StatelessWidget {
  final String bookId;
   const BookDetailsPage({super.key, required this.bookId});

  Widget _row(BuildContext context, IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label, style: Theme.of(context).textTheme.bodySmall),
      subtitle: Text(value, style: Theme.of(context).textTheme.bodyLarge),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final book = state.bookById(bookId);
    if (book == null) return Scaffold(appBar: AppBar());

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('book_details')),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AddBookPage(book: book))),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final ok = await showDialog<bool>(  context: context,
                builder: (ctx) => AlertDialog(
                  content: Text(ctx.tr('delete_confirm')),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: Text(ctx.tr('cancel'))),
                    FilledButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: Text(ctx.tr('delete'))),
                  ],
                ),
              );
              if (ok == true && context.mounted) {
                state.deleteBook(book.id);
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: ListView(
        children: [
          Container(
            height: 140,
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Center(
              child: Icon(Icons.menu_book,
                  size: 72, color: Theme.of(context).colorScheme.primary),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(book.name, style: Theme.of(context).textTheme.headlineSmall),
          ),
          _row(context, Icons.person, context.tr('author'), book.author),
          _row(context, Icons.category, context.tr('category'), context.trCat(book.category)),
          _row(context, Icons.inventory_2, context.tr('quantity'), '${book.quantity}'),
          _row(context, Icons.attach_money, context.tr('price'),
              book.price.toStringAsFixed(2)),
          _row(context, Icons.notes, context.tr('description'), book.description),
        ],
      ),
    );
  }
}
