import 'package:flutter/material.dart';
import '../../../core/app_state.dart';
import '../../strings/strings.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  int _days = 7;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // ----- Report 1: orders & borrowed books over time -----
    final bucketSize = _days == 7 ? 1 : 5;
    final bucketCount = (_days / bucketSize).ceil();
    final ordersPerBucket = List<int>.filled(bucketCount, 0);
    final booksPerBucket = List<int>.filled(bucketCount, 0);

    // ----- Report 2: borrowed books by category -----
    final byCategory = <String, int>{};

    int totalOrders = 0;
    int totalBooks = 0;

    for (final o in state.orders) {
      final d = DateTime(o.createdAt.year, o.createdAt.month, o.createdAt.day);
      final daysAgo = today.difference(d).inDays;
      if (daysAgo < 0 || daysAgo >= _days) continue;
      final idx = (_days - 1 - daysAgo) ~/ bucketSize;
      ordersPerBucket[idx] += 1;
      booksPerBucket[idx] += o.totalBooks;
      totalOrders += 1;
      totalBooks += o.totalBooks;
      for (final i in o.items) {
        byCategory[i.category] = (byCategory[i.category] ?? 0) + i.qty;
      }
    }

    final labels = <String>[
      for (int i = 0; i < bucketCount; i++)
        fmtDate(today.subtract(Duration(days: _days - 1 - i * bucketSize)))
            .substring(5),
    ];
    final stock = state.books.fold<int>(0, (s, b) => s + b.quantity);

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        SegmentedButton<int>(
          segments: [
            ButtonSegment(value: 7, label: Text(context.tr('last_7'))),
            ButtonSegment(value: 30, label: Text(context.tr('last_30'))),
          ],
          selected: {_days},
          onSelectionChanged: (s) => setState(() => _days = s.first),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _StatCard(context.tr('orders_count'), '$totalOrders', Icons.receipt_long),
            _StatCard(context.tr('books_borrowed'), '$totalBooks', Icons.menu_book),
            _StatCard(context.tr('total_stock'), '$stock', Icons.inventory_2),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr('report_time'),
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Row(children: [
                  _Legend(Theme.of(context).colorScheme.primary, context.tr('orders_count')),
                  const SizedBox(width: 16),
                  _Legend(Theme.of(context).colorScheme.tertiary, context.tr('books_borrowed')),
                ]),
                const SizedBox(height: 12),
                _TimeChart(
                    labels: labels, a: ordersPerBucket, b: booksPerBucket),
              ],
            ),
          ),
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr('report_category'),
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                if (byCategory.isEmpty)
                  Text(context.tr('no_orders'))
                else
                  _CategoryBars(data: byCategory),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _StatCard(this.label, this.value, this.icon);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 6),
              Text(value, style: Theme.of(context).textTheme.headlineSmall),
              Text(label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend(this.color, this.label);

  @override
  Widget build(BuildContext context) => Row(children: [
        Container(width: 12, height: 12, color: color),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ]);
}

/// Simple grouped vertical bar chart (no external packages).
class _TimeChart extends StatelessWidget {
  final List<String> labels;
  final List<int> a;
  final List<int> b;
  const _TimeChart({required this.labels, required this.a, required this.b});

  @override
  Widget build(BuildContext context) {
    final maxV = [...a, ...b].fold<int>(1, (m, v) => v > m ? v : m);
    const chartH = 120.0;
    final scheme = Theme.of(context).colorScheme;

    Widget bar(int v, Color c) => Container(
          width: 8,
          height: v == 0 ? 2 : chartH * v / maxV,
          decoration: BoxDecoration(
              color: c, borderRadius: BorderRadius.circular(2)),
        );

    return SizedBox(
      height: chartH + 40,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (int i = 0; i < labels.length; i++)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text('${b[i]}', style: const TextStyle(fontSize: 10)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      bar(a[i], scheme.primary),
                      const SizedBox(width: 2),
                      bar(b[i], scheme.tertiary),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(labels[i], style: const TextStyle(fontSize: 10)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _CategoryBars extends StatelessWidget {
  final Map<String, int> data;
  const _CategoryBars({required this.data});

  @override
  Widget build(BuildContext context) {
    final entries = data.entries.toList()
      ..sort((x, y) => y.value.compareTo(x.value));
    final maxV = entries.first.value;
    return Column(
      children: [
        for (final e in entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                SizedBox(width: 90, child: Text(context.trCat(e.key), overflow: TextOverflow.ellipsis)),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                        value: e.value / maxV, minHeight: 14),
                  ),
                ),
                SizedBox(
                    width: 32,
                    child: Text('${e.value}', textAlign: TextAlign.end)),
              ],
            ),
          ),
      ],
    );
  }
}
