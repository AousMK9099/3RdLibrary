enum OrderStatus { preparing, sent, received }

enum PaymentStatus { unpaid, paid }

class Book {
  Book({
    required this.id,
    required this.name,
    required this.category,
    required this.author,
    required this.quantity,
    required this.price,
    required this.description,
  });

  final String id;
  String name;
  String category;
  String author;
  int quantity;
  double price;
  String description;
}

class OrderItem {
  OrderItem({
    required this.bookId,
    required this.bookName,
    required this.category,
    required this.qty,
    required this.returnDate,
  });

  final String bookId;
  final String bookName;
  final String category;
  final int qty;
  final DateTime returnDate;
}

class Order {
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

  final String id;
  final String customerName;
  final String phone;
  final String address;
  final String paymentInfo;
  final List<OrderItem> items;
  final DateTime createdAt;
  OrderStatus status;
  PaymentStatus payment;
  bool stockDeducted;

  int get totalBooks => items.fold(0, (total, item) => total + item.qty);
}

class AppNotification {
  const AppNotification(this.title, this.body, this.isReturnReminder);

  final String title;
  final String body;
  final bool isReturnReminder;
}
