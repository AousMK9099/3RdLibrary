import 'package:flutter/material.dart';
import '../../../core/app_state.dart';
import '../../strings/strings.dart';
import '../../../core/models.dart';
import '../books/add_book_page.dart';
import '../books/book_details_page.dart';
import '../notifications/notifications_page.dart';
import '../../widgets/widgets.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final count = state.notifications.length;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        PageTitle(context.tr('welcome_home'), actions: [
          IconButton(
            tooltip: context.tr('add_book'),
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const AddBookPage())),
          ),
          IconButton(
            tooltip: context.tr('notifications'),
            icon: Badge(
              isLabelVisible: count > 0,
              label: Text('$count'),
              child: const Icon(Icons.notifications_outlined),
            ),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const NotificationsPage())),
          ),
        ]),
        if (state.books.isEmpty)
          Padding(
            padding: const EdgeInsets.all(32),
            child: Center(child: Text(context.tr('no_books'))),
          ),
        for (final c in state.categories)
          _CategoryRow(
            title: c,
            books: state.books.where((b) => b.category == c).toList(),
          ),
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  final String title;
  final List<Book> books;
  const _CategoryRow({required this.title, required this.books});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text(context.trCat(title),
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
          ),
          SizedBox(
            height: 190,
            child: Stack(
              children: [
                ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: books.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, i) => BookCard(book: books[i]),
                ),
                if (books.length > 2)
                  PositionedDirectional(
                    end: 8,
                    top: 70,
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: cardFill(context),
                      child: Icon(Icons.arrow_forward,
                          size: 18,
                          color: Theme.of(context).colorScheme.primary),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class BookCard extends StatelessWidget {
  final Book book;
  const BookCard({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: cardFill(context),
      elevation: 1,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => BookDetailsPage(bookId: book.id)),
        ),
        child: SizedBox(
          width: 118,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Center(
                    child: Icon(Icons.book, size: 44, color: scheme.onSurface),
                  ),
                ),
                Text(book.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12)),
                Text(book.author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w600)),
                Text(
                  book.quantity > 0
                      ? '${context.tr('qty_short')}: ${book.quantity}'
                      : context.tr('out_of_stock'),
                  style: TextStyle(
                      fontSize: 11,
                      color: book.quantity > 0 ? scheme.primary : scheme.error),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
