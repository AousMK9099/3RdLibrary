import 'package:flutter/foundation.dart';

import '../models/book.dart';

class CartOrder {
  const CartOrder({
    required this.books,
    required this.location,
    required this.paymentMethod,
    required this.createdAt,
  });

  final List<Book> books;
  final String location;
  final String paymentMethod;
  final DateTime createdAt;

  double get total => books.fold(0, (sum, book) => sum + book.price);
}

class CartState extends ChangeNotifier {
  final List<Book> _books = [];
  final List<CartOrder> _orders = [];

  List<Book> get books => List.unmodifiable(_books);
  List<CartOrder> get orders => List.unmodifiable(_orders);
  double get total => _books.fold(0, (sum, book) => sum + book.price);

  bool addBook(Book book) {
    final alreadyAdded = _books.any(
      (item) => item.title == book.title && item.author == book.author,
    );
    if (alreadyAdded) return false;

    _books.add(book);
    notifyListeners();
    return true;
  }

  void removeBook(Book book) {
    _books.removeWhere(
      (item) => item.title == book.title && item.author == book.author,
    );
    notifyListeners();
  }

  void submitOrder({
    required String location,
    required String paymentMethod,
  }) {
    if (_books.isEmpty) {
      throw StateError('Cannot submit an order with an empty cart.');
    }

    _orders.add(
      CartOrder(
        books: List.unmodifiable(_books),
        location: location,
        paymentMethod: paymentMethod,
        createdAt: DateTime.now(),
      ),
    );
    _books.clear();
    notifyListeners();
  }
}
