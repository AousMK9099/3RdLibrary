import 'package:flutter/material.dart';
import '../../../core/app_state.dart';
import '../../strings/strings.dart';
import '../../../core/models.dart';
import 'orders_page.dart' show statusColor;

class OrderDetailsPage extends StatelessWidget {
  final String orderId;
  const OrderDetailsPage({super.key, required this.orderId});

  Widget _info(BuildContext context, IconData icon, String label, String value) =>
      ListTile(
        dense: true,
        leading: Icon(icon),
        title: Text(label, style: Theme.of(context).textTheme.bodySmall),
        subtitle: Text(value, style: Theme.of(context).textTheme.bodyLarge),
      );

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final o = state.orderById(orderId);
    if (o == null) return Scaffold(appBar: AppBar());

    // The status can only move forward: preparing -> sent -> received.
    final allowed =
        OrderStatus.values.where((s) => s.index >= o.status.index).toList();

    return Scaffold(
      appBar: AppBar(title: Text('${context.tr('order_details')} ${o.id}')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            child: Column(
              children: [
                _info(context, Icons.person, context.tr('customer'), o.customerName),
                _info(context, Icons.phone, context.tr('phone'), o.phone),
                _info(context, Icons.location_on, context.tr('address'), o.address),
                _info(context, Icons.payment, context.tr('payment_info'), o.paymentInfo),
                _info(context, Icons.calendar_today, 'Date', fmtDate(o.createdAt)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(context.tr('items'), style: Theme.of(context).textTheme.titleMedium),
          Card(
            child: Column(
              children: [
                for (final i in o.items)
                  ListTile(
                    leading: const Icon(Icons.book),
                    title: Text('${i.bookName}  ×${i.qty}'),
                    subtitle: Text(
                        '${context.tr('return_date')}: ${fmtDate(i.returnDate)}'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.tr('status'),
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final s in OrderStatus.values)
                        ChoiceChip(
                          label: Text(context.tr(s.name)),
                          selected: o.status == s,
                          selectedColor: statusColor(s).withValues(alpha: 0.25),
                          onSelected: allowed.contains(s) && o.status != s
                              ? (_) => state.setOrderStatus(o, s)
                              : null,
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    o.stockDeducted
                        ? context.tr('stock_deducted')
                        : context.tr('stock_note'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Divider(height: 28),
                  Text(context.tr('payment'),
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  SegmentedButton<PaymentStatus>(
                    segments: [
                      for (final p in PaymentStatus.values)
                        ButtonSegment(value: p, label: Text(context.tr(p.name))),
                    ],
                    selected: {o.payment},
                    onSelectionChanged: (set) => state.setPayment(o, set.first),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
