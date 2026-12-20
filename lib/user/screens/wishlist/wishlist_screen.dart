import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import '../../models/book.dart';

final ValueNotifier<List<Book>> wishlistBooks = ValueNotifier<List<Book>>([]);

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  Widget _buildBookGrid(BuildContext context, List<Book> books) {
    if (books.isEmpty) {
      return Center(
        child: Text(
          AppStrings.of(context).text('No books in your wishlist yet.'),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(14),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.7,
      ),
      itemCount: books.length,
      itemBuilder: (context, index) {
        final book = books[index];

        return Card(
          clipBehavior: Clip.antiAlias,
          elevation: 5,
          shadowColor: Theme.of(
            context,
          ).colorScheme.primary.withValues(alpha: 0.18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Image.network(
                  book.coverImageUrl,
                  fit: BoxFit.cover,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ValueListenableBuilder<List<Book>>(
        valueListenable: wishlistBooks,
        builder: (context, books, _) => _buildBookGrid(context, books),
      ),
    );
  }
}
