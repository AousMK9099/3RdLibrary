import 'package:flutter_test/flutter_test.dart';
import 'package:library_frontend/user/cart/cart_state.dart';
import 'package:library_frontend/user/models/book.dart';

void main() {
  const firstBook = Book(
    title: 'First book',
    author: 'Author',
    coverImageUrl: 'https://example.com/first.jpg',
    price: 12.5,
  );
  const secondBook = Book(
    title: 'Second book',
    author: 'Author',
    coverImageUrl: 'https://example.com/second.jpg',
    price: 7.5,
  );

  group('CartState', () {
    test('adds unique books and calculates the total', () {
      final cart = CartState();

      expect(cart.addBook(firstBook), isTrue);
      expect(cart.addBook(firstBook), isFalse);
      expect(cart.addBook(secondBook), isTrue);
      expect(cart.books, [firstBook, secondBook]);
      expect(cart.total, 20);
    });

    test('removes a book and submits an order without payment credentials', () {
      final cart = CartState()
        ..addBook(firstBook)
        ..addBook(secondBook)
        ..removeBook(firstBook);

      cart.submitOrder(
        location: 'Main Street',
        paymentMethod: 'Bank transfer',
      );

      expect(cart.books, isEmpty);
      expect(cart.orders, hasLength(1));
      expect(cart.orders.single.books, [secondBook]);
      expect(cart.orders.single.location, 'Main Street');
      expect(cart.orders.single.paymentMethod, 'Bank transfer');
      expect(cart.orders.single.total, 7.5);
    });

    test('does not submit an empty cart', () {
      final cart = CartState();

      expect(
        () => cart.submitOrder(
          location: 'Main Street',
          paymentMethod: 'Cash on delivery',
        ),
        throwsStateError,
      );
    });
  });
}
