import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../core/app_state.dart';
import '../../core/models.dart';

/// Every backend call lives here. Change paths / JSON keys to match Laravel.
class ApiAppState extends AppState {
  ApiAppState(this.baseUrl) {
    books.clear(); // drop the demo data
    orders.clear();
  }

  final String baseUrl; // e.g. http://127.0.0.1:8000/api
  final messenger = GlobalKey<ScaffoldMessengerState>();
  String? _token;

  Future<dynamic> _send(String method, String path, [Map<String, dynamic>? body]) async {
    final req = http.Request(method, Uri.parse('$baseUrl$path'))
      ..headers.addAll({
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      });
    if (body != null) req.body = jsonEncode(body);
    final res = await http.Response.fromStream(
        await req.send().timeout(const Duration(seconds: 15)));
    if (res.statusCode >= 300) throw Exception('$method $path: ${res.statusCode}');
    return res.body.isEmpty ? null : jsonDecode(res.body);
  }

  /// Runs a request, shows any error, returns whether it worked.
  Future<bool> _try(Future<void> Function() action) async {
    try {
      await action();
      notifyListeners();
      return true;
    } catch (e) {
      messenger.currentState?.showSnackBar(SnackBar(content: Text('$e')));
      return false;
    }
  }

  // Accepts both [..] and Laravel resources {"data": [..]}.
  List _list(dynamic j) => (j is Map ? j['data'] : j) as List;

  Future<void> load() async {
    final b = _list(await _send('GET', '/books'));
    final o = _list(await _send('GET', '/orders'));
    books
      ..clear()
      ..addAll(b.map((j) => Book(
            id: '${j['id']}',
            name: j['name'],
            category: j['category'],
            author: j['author'],
            quantity: int.parse('${j['quantity']}'),
            price: double.parse('${j['price']}'),
            description: j['description'] ?? '',
          )));
    orders
      ..clear()
      ..addAll(o.map((j) => Order(
            id: '${j['id']}',
            customerName: j['customer_name'],
            phone: j['phone'],
            address: j['address'],
            paymentInfo: j['payment_info'],
            createdAt: DateTime.parse(j['created_at']),
            status: OrderStatus.values.byName(j['status']),
            payment: PaymentStatus.values.byName(j['payment']),
            stockDeducted: j['stock_deducted'] == true || j['stock_deducted'] == 1,
            items: [
              for (final i in j['items'])
                OrderItem(
                  bookId: '${i['book_id']}',
                  bookName: i['book_name'],
                  category: i['category'],
                  qty: int.parse('${i['qty']}'),
                  returnDate: DateTime.parse(i['return_date']),
                )
            ],
          )));
  }

  @override
  Future<bool> login(String phone, String password) => _try(() async {
        final j = await _send('POST', '/login', {'phone': phone.trim(), 'password': password});
        _token = j['token'];
        await load();
        loggedIn = true;
      });

  @override
  void logout() {
    _token = null;
    super.logout();
  }

  Map<String, dynamic> _book(String name, String category, String author,
          int quantity, double price, String description) =>
      {
        'name': name,
        'category': category,
        'author': author,
        'quantity': quantity,
        'price': price,
        'description': description,
      };

  @override
  Future<void> addBook({
    required String name,
    required String category,
    required String author,
    required int quantity,
    required double price,
    required String description,
  }) =>
      _try(() async {
        await _send('POST', '/books',
            _book(name, category, author, quantity, price, description));
        await load();
      });

  // The page has already edited the object; reload restores it if saving fails.
  @override
  Future<void> updateBook(Book b) async {
    final ok = await _try(() => _send('PUT', '/books/${b.id}',
        _book(b.name, b.category, b.author, b.quantity, b.price, b.description)));
    if (!ok) await _try(load);
  }

  @override
  Future<void> deleteBook(String id) => _try(() async {
        await _send('DELETE', '/books/$id');
        await load();
      });

  // Ids are URL-encoded because an order id may contain '#'.
  Future<void> _patchOrder(Order o, Map<String, dynamic> body) => _try(() async {
        await _send('PATCH', '/orders/${Uri.encodeComponent(o.id)}', body);
        await load(); // the server deducts stock
      });

  @override
  Future<void> setOrderStatus(Order order, OrderStatus status) =>
      _patchOrder(order, {'status': status.name});

  @override
  Future<void> setPayment(Order order, PaymentStatus payment) =>
      _patchOrder(order, {'payment': payment.name});

  @override
  Future<void> changePhone(String phone) =>
      _try(() => _send('PUT', '/profile/phone', {'phone': phone.trim()}));

  @override
  Future<bool> changePassword(String oldPassword, String newPassword) =>
      _try(() => _send('PUT', '/profile/password',
          {'old_password': oldPassword, 'new_password': newPassword}));
}
