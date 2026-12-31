import 'dart:async';

import 'package:flutter/material.dart';

import 'models.dart';

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    if (scope == null) {
      throw StateError('AppScope is missing from the widget tree.');
    }
    return scope.notifier!;
  }
}

String fmtDate(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

class AppState extends ChangeNotifier {
  bool loggedIn = false;
  Locale locale = const Locale('ar');
  ThemeMode themeMode = ThemeMode.light;

  String adminPhone = '0999999999';
  String adminPassword = '1234';
  String ownerName = 'Library Owner';

  final List<String> recentSearches = [];
  final List<Book> books = [];
  final List<Order> orders = [];
  int _bookSeq = 100;

  AppState() {
    _seed();
  }

  bool get isArabic => locale.languageCode == 'ar';
  bool get isDark => themeMode == ThemeMode.dark;

  void toggleLanguage() => setLanguage(isArabic ? 'en' : 'ar');

  void setLanguage(String code) {
    locale = Locale(code);
    notifyListeners();
  }

  void setDark(bool value) {
    themeMode = value ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  FutureOr<bool> login(String phone, String password) {
    if (phone.trim() != adminPhone || password != adminPassword) return false;
    loggedIn = true;
    notifyListeners();
    return true;
  }

  void logout() {
    loggedIn = false;
    notifyListeners();
  }

  void changePhone(String phone) {
    adminPhone = phone.trim();
    notifyListeners();
  }

  FutureOr<bool> changePassword(String oldPassword, String newPassword) {
    if (oldPassword != adminPassword) return false;
    adminPassword = newPassword;
    notifyListeners();
    return true;
  }

  void addRecent(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    recentSearches.remove(trimmed);
    recentSearches.insert(0, trimmed);
    if (recentSearches.length > 8) recentSearches.removeLast();
    notifyListeners();
  }

  List<String> get categories {
    final result = books.map((book) => book.category).toSet().toList()..sort();
    return result;
  }

  Book? bookById(String id) {
    for (final book in books) {
      if (book.id == id) return book;
    }
    return null;
  }

  void addBook({
    required String name,
    required String category,
    required String author,
    required int quantity,
    required double price,
    required String description,
  }) {
    books.add(
      Book(
        id: 'b${_bookSeq++}',
        name: name,
        category: category,
        author: author,
        quantity: quantity,
        price: price,
        description: description,
      ),
    );
    notifyListeners();
  }

  void updateBook(Book book) {
    if (!books.any((current) => current.id == book.id)) return;
    notifyListeners();
  }

  void deleteBook(String id) {
    books.removeWhere((book) => book.id == id);
    notifyListeners();
  }

  List<Book> searchBooks(String query, String? category) {
    final normalizedQuery = query.trim().toLowerCase();
    return books.where((book) {
      if (category != null && book.category != category) return false;
      return normalizedQuery.isEmpty ||
          book.name.toLowerCase().contains(normalizedQuery) ||
          book.category.toLowerCase().contains(normalizedQuery) ||
          book.author.toLowerCase().contains(normalizedQuery);
    }).toList();
  }

  List<Book> searchBooksByTags(String query, Set<String> tags) {
    final normalizedQuery = query.trim().toLowerCase();
    return books.where((book) {
      if (tags.isNotEmpty && !tags.contains(book.category)) return false;
      return normalizedQuery.isEmpty ||
          book.name.toLowerCase().contains(normalizedQuery) ||
          book.category.toLowerCase().contains(normalizedQuery) ||
          book.author.toLowerCase().contains(normalizedQuery);
    }).toList();
  }

  Order? orderById(String id) {
    for (final order in orders) {
      if (order.id == id) return order;
    }
    return null;
  }

  void setOrderStatus(Order order, OrderStatus status) {
    order.status = status;
    if (status == OrderStatus.sent && !order.stockDeducted) {
      for (final item in order.items) {
        final book = bookById(item.bookId);
        if (book != null) {
          book.quantity = (book.quantity - item.qty).clamp(0, 1 << 30).toInt();
        }
      }
      order.stockDeducted = true;
    }
    notifyListeners();
  }

  void setPayment(Order order, PaymentStatus payment) {
    order.payment = payment;
    notifyListeners();
  }

  List<AppNotification> get notifications {
    final result = <AppNotification>[];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    for (final order in orders) {
      if (order.status == OrderStatus.preparing) {
        result.add(
          AppNotification(
            'new_order',
            '${order.id} - ${order.customerName}',
            false,
          ),
        );
      }
      if (order.status == OrderStatus.sent) {
        for (final item in order.items) {
          final days = item.returnDate.difference(today).inDays;
          if (days <= 3) {
            result.add(
              AppNotification(
                'return_due',
                '${order.customerName} - ${item.bookName} ($days)',
                true,
              ),
            );
          }
        }
      }
    }
    return result;
  }

  void _seed() {
    books.addAll([
      Book(id: 'b1', name: 'Pride and Prejudice', category: 'Romance', author: 'Jane Austen', quantity: 6, price: 12.5, description: 'A classic novel about manners and marriage.'),
      Book(id: 'b2', name: 'Les Misérables', category: 'Fiction', author: 'Victor Hugo', quantity: 3, price: 15, description: 'The story of Jean Valjean in 19th century France.'),
      Book(id: 'b3', name: 'The Hobbit', category: 'Fantasy', author: 'J. R. R. Tolkien', quantity: 4, price: 30, description: 'A hobbit joins a quest for treasure.'),
      Book(id: 'b4', name: 'Murder on the Orient Express', category: 'Mystery', author: 'Agatha Christie', quantity: 2, price: 25, description: 'Hercule Poirot solves a murder on a train.'),
      Book(id: 'b5', name: 'Dune', category: 'Science Fiction', author: 'Frank Herbert', quantity: 5, price: 18, description: 'Politics and survival on a desert planet.'),
      Book(id: 'b6', name: 'Sapiens', category: 'History', author: 'Yuval Noah Harari', quantity: 7, price: 20, description: 'A brief history of humankind.'),
    ]);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    OrderItem item(String id, int quantity, int returnInDays) {
      final book = books.firstWhere((book) => book.id == id);
      return OrderItem(
        bookId: book.id,
        bookName: book.name,
        category: book.category,
        qty: quantity,
        returnDate: today.add(Duration(days: returnInDays)),
      );
    }

    orders.addAll([
      Order(id: '#1001', customerName: 'Ahmad Khalil', phone: '0933111222', address: 'Damascus - Mazzeh', paymentInfo: 'Cash on delivery', items: [item('b1', 1, 10), item('b3', 1, 14)], createdAt: today.subtract(const Duration(days: 1))),
      Order(id: '#1002', customerName: 'Lina Haddad', phone: '0944333444', address: 'Damascus - Kafr Sousa', paymentInfo: 'Cash on delivery', items: [item('b5', 2, 2)], createdAt: today.subtract(const Duration(days: 4)), status: OrderStatus.sent, payment: PaymentStatus.paid, stockDeducted: true),
      Order(id: '#1003', customerName: 'Omar Saleh', phone: '0955555666', address: 'Homs - Al Hamra', paymentInfo: 'Bank transfer', items: [item('b6', 1, 7), item('b2', 1, 7)], createdAt: today.subtract(const Duration(days: 8)), status: OrderStatus.received, payment: PaymentStatus.paid, stockDeducted: true),
      Order(id: '#1004', customerName: 'Rana Youssef', phone: '0966777888', address: 'Aleppo - Aziziyah', paymentInfo: 'Cash on delivery', items: [item('b4', 1, 12)], createdAt: today.subtract(const Duration(days: 11)), status: OrderStatus.received, payment: PaymentStatus.paid, stockDeducted: true),
      Order(id: '#1005', customerName: 'Sami Nasser', phone: '0977999000', address: 'Damascus - Abu Rummaneh', paymentInfo: 'Cash on delivery', items: [item('b1', 2, 9)], createdAt: today),
    ]);
  }
}
