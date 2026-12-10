import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import '../../models/book.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  List<Book> _getSampleBooks() {
    return List.generate(
      5,
      (index) => Book(
        title: 'Book Title $index',
        author: 'Author Name $index',
        coverImageUrl: 'https://picsum.photos/200/300?random=$index',
      ),
    );
  }

  Widget _buildBookGrid(BuildContext context, List<Book> books) {
    if (books.isEmpty) {
      return Center(
        child: Text(AppStrings.of(context).text('No books in your wishlist yet.')),
      );
    }

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.7,
      ),
      itemCount: books.length,
      itemBuilder: (context, index) {
        final book = books[index];

        return Card(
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
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      book.author,
                      style: const TextStyle(fontSize: 14),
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
      body: _buildBookGrid(context, _getSampleBooks()),
    );
  }
}
