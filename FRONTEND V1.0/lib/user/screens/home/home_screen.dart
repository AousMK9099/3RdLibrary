import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import '../../widgets/horizontal_book_list.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const List<String> _categories = [
    'Fiction',
    'Fantasy',
    'Romance',
    'Mystery',
    'Science Fiction',
    'History',
    'Biography',
    'Children',
  ];

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        const horizontalPadding = 16.0;
        final contentWidth = constraints.maxWidth - horizontalPadding * 2;
        final cardSlotWidth = contentWidth / 3;

        return ListView.separated(
          padding: const EdgeInsets.all(horizontalPadding),
          itemCount: _categories.length,
          separatorBuilder: (context, index) => const SizedBox(height: 20),
          itemBuilder: (context, index) => HorizontalBookList(
            title: strings.category(_categories[index]),
            books: generateBookList(5),
            cardSlotWidth: cardSlotWidth,
          ),
        );
      },
    );
  }

  Card buildBookCard(String imageUrl, String title, String author) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const Center(child: Icon(Icons.book, size: 48));
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(author, maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Card> generateBookList(int itemCount) {
    List<Card> bookList = [];
    for (int i = 0; i < itemCount; i++) {
      bookList.add(
        buildBookCard(
          'https://example.com/book_cover_$i.jpg',
          'Book Title $i',
          'Author $i',
        ),
      );
    }
    return bookList;
  }
}
