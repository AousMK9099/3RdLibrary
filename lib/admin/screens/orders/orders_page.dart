import 'package:flutter/material.dart';
import '../../../core/app_state.dart';
import '../../strings/strings.dart';
import '../../../core/models.dart';
import 'order_details_page.dart';

Color statusColor(OrderStatus s) {
  switch (s) {
    case OrderStatus.preparing:
      return Colors.orange;
    case OrderStatus.sent:
      return Colors.blue;
    case OrderStatus.received:
      return Colors.green;
  }
}

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  OrderStatus? _filter; // null = all

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final orders = state.orders
        .where((o) => _filter == null || o.status == _filter)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return Column(
      children: [
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(12),
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: ChoiceChip(
                  label: Text(context.tr('all')),
                  selected: _filter == null,
                  onSelected: (_) => setState(() => _filter = null),
                ),
              ),
              for (final s in OrderStatus.values)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    label: Text(context.tr(s.name)),
                    selected: _filter == s,
                    onSelected: (_) => setState(() => _filter = s),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: orders.isEmpty
              ? Center(child: Text(context.tr('no_orders')))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  itemCount: orders.length,
                  itemBuilder: (context, i) {
                    final o = orders[i];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              statusColor(o.status).withValues(alpha: 0.15),
                          child: Icon(Icons.receipt_long,
                              color: statusColor(o.status)),
                        ),
                        title: Text('${o.id}  •  ${o.customerName}'),
                        subtitle: Text(
                            '${fmtDate(o.createdAt)}  •  ${o.totalBooks} ${context.tr('items')}'),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(context.tr(o.status.name),
                                style: TextStyle(
                                    color: statusColor(o.status),
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text(context.tr(o.payment.name),
                                style: TextStyle(
                                    color: o.payment == PaymentStatus.paid
                                        ? Colors.green[700]
                                        : Colors.red)),
                          ],
                        ),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => OrderDetailsPage(orderId: o.id)),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
