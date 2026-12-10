import 'package:flutter/material.dart';
import 'models.dart';

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

String fmtDate(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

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

  // authurization...
  bool login(String phone, String password) {
    if (phone.trim() == adminPhone && password == adminPassword) {
      loggedIn = true;
      notifyListeners();
      return true;
    }
    return false;
  }

  void logout() {
    loggedIn = false;
    notifyListeners();
  }

  void changePhone(String phone) {
    adminPhone = phone.trim();
    notifyListeners();
  }

  /// Returns false wrong pass
  bool changePassword(String oldPass, String newPass) {
    if (oldPass != adminPassword) return false;
    adminPassword = newPass;
    notifyListeners();
    return true;
  }

  // lang and theme..
  bool get isArabic => locale.languageCode == 'ar';
  bool get isDark => themeMode == ThemeMode.dark;

  void toggleLanguage() {
    locale = isArabic ? const Locale('en') : const Locale('ar');
    notifyListeners();
  }

  void setLanguage(String code) {
    locale = Locale(code);
    notifyListeners();
  }

  void setDark(bool v) {
    themeMode = v ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  // last search
  void addRecent(String q) {
    final t = q.trim();
    if (t.isEmpty) return;
    recentSearches.remove(t);
    recentSearches.insert(0, t);
    if (recentSearches.length > 8) recentSearches.removeLast();
    notifyListeners();
  }

  // books
  List<String> get categories {
    final set = books.map((b) => b.category).toSet().toList()..sort();
    return set;
  }

  Book? bookById(String id) {
    for (final b in books) {
      if (b.id == id) return b;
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
    books.add(Book(
      id: 'b${_bookSeq++}',
      name: name,
      category: category,
      author: author,
      quantity: quantity,
      price: price,
      description: description,
    ));
    notifyListeners();
  }

  void updateBook(Book b) => notifyListeners();

  void deleteBook(String id) {
    books.removeWhere((b) => b.id == id);
    notifyListeners();
  }

  // 1 catagory search
  List<Book> searchBooks(String query, String? category) {
    final q = query.trim().toLowerCase();
    return books.where((b) {
      if (category != null && b.category != category) return false;
      if (q.isEmpty) return true;
      return b.name.toLowerCase().contains(q) ||
          b.category.toLowerCase().contains(q) ||
          b.author.toLowerCase().contains(q);
    }).toList();
  }

  // Search by text
  List<Book> searchBooksByTags(String query, Set<String> tags) {
    final q = query.trim().toLowerCase();
    return books.where((b) {
      if (tags.isNotEmpty && !tags.contains(b.category)) return false;
      if (q.isEmpty) return true;
      return b.name.toLowerCase().contains(q) ||
          b.category.toLowerCase().contains(q) ||
          b.author.toLowerCase().contains(q);
    }).toList();
  }

  Order? orderById(String id) {
    for (final o in orders) {
      if (o.id == id) return o;
    }
    return null;
  }

  void setOrderStatus(Order o, OrderStatus s) {
    o.status = s;
    if (s == OrderStatus.sent && !o.stockDeducted) {
      for (final item in o.items) {
        final book = bookById(item.bookId);
        if (book != null) {
          book.quantity = (book.quantity - item.qty).clamp(0, 1 << 30);
        }
      }
      o.stockDeducted = true;
    }
    notifyListeners();
  }

  void setPayment(Order o, PaymentStatus p) {
    o.payment = p;
    notifyListeners();
  }

  // notifications
  List<AppNotification> get notifications {
    final list = <AppNotification>[];
    final today = DateTime.now();
    for (final o in orders) {
      if (o.status == OrderStatus.preparing) {
        list.add(AppNotification(
            'new_order', '${o.id} - ${o.customerName}', false));
      }
      if (o.status == OrderStatus.sent) {
        for (final i in o.items) {
          final days = i.returnDate
              .difference(DateTime(today.year, today.month, today.day))
              .inDays;
          if (days <= 3) {
            list.add(AppNotification(
                'return_due', '${o.customerName} - ${i.bookName} ($days)', true));
          }
        }
      }
    }
    return list;
  }

  // books
  void _seed() {
    books.addAll([
      Book(id: 'b1', name: 'Pride and Prejudice', category: 'Novels', author: 'Jane Austen', quantity: 6, price: 12.5, description: 'A classic novel about manners and marriage.'),
      Book(id: 'b2', name: 'Les Misérables', category: 'Novels', author: 'Victor Hugo', quantity: 3, price: 15, description: 'The story of Jean Valjean in 19th century France.'),
      Book(id: 'b3', name: 'Clean Code', category: 'Programming', author: 'Robert C. Martin', quantity: 4, price: 30, description: 'A handbook of agile software craftsmanship.'),
      Book(id: 'b4', name: 'Dart in Action', category: 'Programming', author: 'Chris Buckett', quantity: 2, price: 25, description: 'Learn the Dart language and its tooling.'),
      Book(id: 'b5', name: 'A Brief History of Time', category: 'Science', author: 'Stephen Hawking', quantity: 5, price: 18, description: 'From the Big Bang to black holes.'),
      Book(id: 'b6', name: 'Sapiens', category: 'History', author: 'Yuval Noah Harari', quantity: 7, price: 20, description: 'A brief history of humankind.'),
    ]);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    OrderItem item(String id, int qty, int returnInDays) {
      final b = books.firstWhere((b) => b.id == id);
      return OrderItem(
        bookId: b.id,
        bookName: b.name,
        category: b.category,
        qty: qty,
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
