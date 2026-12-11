import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:library_frontend/user/cart/cart_state.dart';
import 'package:library_frontend/user/models/book.dart';
import 'package:library_frontend/user/screens/cart/cart_screen.dart';

void main() {
  testWidgets(
    'checkout confirms a cash-on-delivery order and clears the cart',
    (
      tester,
    ) async {
      final cart = CartState()
        ..addBook(
          const Book(
            title: 'Test book',
            author: 'Test author',
            coverImageUrl: 'https://example.com/book.jpg',
            price: 42,
          ),
        );

      await tester.pumpWidget(
        MaterialApp(home: CartScreen(cartState: cart)),
      );

      expect(find.text('My Cart'), findsOneWidget);
      expect(find.text('Test book'), findsOneWidget);
      await tester.tap(find.textContaining('Order Now'));
      await tester.pumpAndSettle();

      expect(find.text('Check Out'), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).at(0),
        '42 Main Street',
      );
      await tester.tap(find.text('Confirm Order'));
      await tester.pumpAndSettle();

      expect(cart.books, isEmpty);
      expect(cart.orders, hasLength(1));
      expect(cart.orders.single.location, '42 Main Street');
      expect(cart.orders.single.paymentMethod, 'Cash on delivery');
      expect(find.text('My Cart'), findsOneWidget);
    },
  );

  testWidgets('Visa checkout validates card details without saving them', (
    tester,
  ) async {
    final cart = CartState()
      ..addBook(
        const Book(
          title: 'Test book',
          author: 'Test author',
          coverImageUrl: 'https://example.com/book.jpg',
          price: 42,
        ),
      );

    await tester.pumpWidget(MaterialApp(home: CartScreen(cartState: cart)));
    await tester.tap(find.textContaining('Order Now'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Visa'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).at(0),
      '42 Main Street',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Test Customer',
    );
    await tester.enterText(
      find.byType(TextFormField).at(2),
      '4242424242424242',
    );
    await tester.enterText(find.byType(TextFormField).at(3), '12/30');
    await tester.enterText(find.byType(TextFormField).at(4), '123');
    await tester.tap(find.text('Confirm Order'));
    await tester.pumpAndSettle();

    expect(cart.orders.single.paymentMethod, 'Visa');
    expect(cart.orders.single.location, '42 Main Street');
    expect(cart.orders.single.toString(), isNot(contains('4242424242424242')));
  });
}
