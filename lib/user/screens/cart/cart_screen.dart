import 'package:flutter/material.dart';

import '../../cart/cart_state.dart';
import '../../l10n/app_strings.dart';
import '../checkout/checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key, required this.cartState});

  final CartState cartState;

  String _priceLabel(double price) => '${price.toStringAsFixed(0)}/-';

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final cart = cartState;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          strings.text('My Cart'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: AnimatedBuilder(
        animation: cart,
        builder: (context, _) {
          if (cart.books.isEmpty) {
            return Center(child: Text(strings.text('Your cart is empty.')));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: cart.books.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final book = cart.books[index];
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: SizedBox(
                      width: 48,
                      height: 64,
                      child: Image.network(
                        book.coverImageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => ColoredBox(
                          color: theme.colorScheme.surfaceContainerHighest,
                          child: const Icon(Icons.menu_book),
                        ),
                      ),
                    ),
                  ),
                  title: Text(
                    book.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(_priceLabel(book.price)),
                  trailing: IconButton(
                    tooltip: strings.text('Remove from cart'),
                    onPressed: () => cart.removeBook(book),
                    icon: Icon(
                      Icons.delete_outline,
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      bottomNavigationBar: AnimatedBuilder(
        animation: cart,
        builder: (context, _) {
          if (cart.books.isEmpty) return const SizedBox.shrink();
          return SafeArea(
            minimum: const EdgeInsets.all(16),
            child: FilledButton(
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => CheckoutScreen(cartState: cartState),
                ),
              ),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              child: Text(
                '${strings.text('Order Now')}  •  ${_priceLabel(cart.total)}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          );
        },
      ),
    );
  }
}
