import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import '../../models/book.dart';
import '../wishlist/wishlist_screen.dart';

class BookDetailsScreen extends StatefulWidget {
  const BookDetailsScreen({
    super.key,
    this.title = 'Really Good Actually',
    this.author = 'Monica Heisey',
    this.coverImageUrl,
    this.price = '299/-',
    this.priceAmount = 299,
    this.onAddToCart,
    this.pages = 208,
    this.stock = 'In Stock',
    this.onWishlistChanged,
    this.description = 'Cartilage is sitting cheerfully, dreaming of traveling the world, in a web of reasons. This book follows its journey through humour and heart as Maggie navigates a messy, honest version of adulthood.',
  });

  final String title;
  final String author;
  final String? coverImageUrl;
  final String price;
  final double priceAmount;
  final bool Function(Book book)? onAddToCart;
  final int pages;
  final String stock;
  final String description;
  final ValueChanged<bool>? onWishlistChanged;

  @override
  State<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends State<BookDetailsScreen> {
  bool _isWishlisted = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Book Details',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: false,
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: IconButton.filledTonal(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back, size: 20),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _BookHeader(
                      title: widget.title,
                      author: widget.author,
                      coverImageUrl: widget.coverImageUrl,
                    ),
                    const SizedBox(height: 18),
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: theme.dividerColor),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: isDark ? 0.28 : 0.12,
                            ),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _BookStats(
                            price: widget.price,
                            pages: widget.pages,
                            stock: widget.stock,
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'About the Book',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  widget.description,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    height: 1.45,
                                    color: isDark
                                        ? Colors.white70
                                        : Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  IconButton.filledTonal(
                    onPressed: () {
                      setState(() => _isWishlisted = !_isWishlisted);
                      if (widget.onWishlistChanged != null) {
                        widget.onWishlistChanged!(_isWishlisted);
                      } else {
                        final books = List<Book>.from(wishlistBooks.value);
                        if (_isWishlisted) {
                          final alreadyExists = books.any(
                            (book) => book.title == widget.title,
                          );
                          if (!alreadyExists) {
                            books.add(
                              Book(
                                title: widget.title,
                                author: widget.author,
                                coverImageUrl:
                                    widget.coverImageUrl ??
                                    'https://via.placeholder.com/200x300',
                              ),
                            );
                          }
                        } else {
                          books.removeWhere(
                            (book) => book.title == widget.title,
                          );
                        }
                        wishlistBooks.value = books;
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            _isWishlisted
                                ? 'Added to your wishlist'
                                : 'Removed from your wishlist',
                          ),
                        ),
                      );
                    },
                    icon: Icon(
                      _isWishlisted
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      size: 28,
                      color: _isWishlisted
                          ? Colors.amber
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                    style: IconButton.styleFrom(
                      minimumSize: const Size(52, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        final added =
                            widget.onAddToCart?.call(
                              Book(
                                title: widget.title,
                                author: widget.author,
                                coverImageUrl:
                                    widget.coverImageUrl ??
                                    'https://via.placeholder.com/200x300',
                                price: widget.priceAmount,
                              ),
                            ) ??
                            false;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              AppStrings.of(context).text(
                                added
                                    ? 'Added to your cart'
                                    : 'This book is already in your cart.',
                              ),
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.shopping_cart_outlined),
                      label: Text(
                        '${AppStrings.of(context).text('Add to Cart')}  |  ${widget.price}',
                      ),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookHeader extends StatelessWidget {
  const _BookHeader({
    required this.title,
    required this.author,
    required this.coverImageUrl,
  });

  final String title;
  final String author;
  final String? coverImageUrl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 116,
            height: 164,
            child: coverImageUrl == null
                ? Container(
                    color: const Color(0xFF7DD3FC),
                    alignment: Alignment.center,
                    child: const Icon(Icons.menu_book_rounded, size: 52),
                  )
                : Image.network(
                    coverImageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: const Color(0xFF7DD3FC),
                      alignment: Alignment.center,
                      child: const Icon(Icons.menu_book_rounded, size: 52),
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                author,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: const [
                  _CategoryChip(label: 'Fiction'),
                  _CategoryChip(label: 'Adventure'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).dividerColor),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }
}

class _BookStats extends StatelessWidget {
  const _BookStats({
    required this.price,
    required this.pages,
    required this.stock,
  });

  final String price;
  final int pages;
  final String stock;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: theme.dividerColor)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _StatItem(label: 'Price', value: price),
          ),
          _StatDivider(),
          Expanded(
            child: _StatItem(label: 'Pages', value: pages.toString()),
          ),
          _StatDivider(),
          Expanded(
            child: _StatItem(label: 'Available', value: stock),
          ),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 46,
      color: Theme.of(context).dividerColor,
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
