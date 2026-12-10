enum OrderStatus { preparing, sent, received }

enum PaymentStatus { unpaid, paid }

class Book {
  final String id;
  String name;
  String category;
  String author;
  int quantity;
  double price;
  String description;

  Book({
    required this.id,
    required this.name,
    required this.category,
    required this.author,
    required this.quantity,
    required this.price,
    required this.description,
  });
}

class OrderItem {
  final String bookId;
  final String bookName;
  final String category;
  final int qty;
  final DateTime returnDate;

  OrderItem({
    required this.bookId,
    required this.bookName,
    required this.category,
    required this.qty,
    required this.returnDate,
  });
}

class Order {
  final String id;
  final String customerName;
  final String phone;
  final String address; // location sent by the customer
  final String paymentInfo; // payment info sent by the customer
  final List<OrderItem> items;
  final DateTime createdAt;
  OrderStatus status;
  PaymentStatus payment;

  /// Prevents deducting the stock twice
  bool stockDeducted;

  Order({
    required this.id,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.paymentInfo,
    required this.items,
    required this.createdAt,
    this.status = OrderStatus.preparing,
    this.payment = PaymentStatus.unpaid,
    this.stockDeducted = false,
  });

  int get totalBooks => items.fold(0, (s, i) => s + i.qty);
}

class AppNotification {
  final String title;
  final String body;
  final bool isReturnReminder;
  AppNotification(this.title, this.body, this.isReturnReminder);
}
