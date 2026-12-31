import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import '../../widgets/shelf_list_tile.dart';

const _exampleBooks = [
  ('The Silent Library', 'Mira Bennett', Color(0xFF315C56)),
  ('Beyond the Stars', 'Jonah Reed', Color(0xFFB36A45)),
  ('A Map of Memories', 'Lena Brooks', Color(0xFF536B8A)),
  ('The Last Garden', 'Amir Cole', Color(0xFF718250)),
  ('Letters from Winter', 'Nora Ellis', Color(0xFF875B62)),
];

const _exampleOrders = [
  _ExampleOrder(
    number: '1048',
    bookCount: 2,
    status: 'In progress',
    date: '24/12/2026',
  ),
  _ExampleOrder(
    number: '1047',
    bookCount: 1,
    status: 'Sent',
    date: '19/12/2026',
  ),
  _ExampleOrder(
    number: '1046',
    bookCount: 4,
    status: 'Received',
    date: '12/12/2026',
  ),
  _ExampleOrder(
    number: '1045',
    bookCount: 3,
    status: 'In progress',
    date: '06/12/2026',
  ),
];

class _ExampleOrder {
  const _ExampleOrder({
    required this.number,
    required this.bookCount,
    required this.status,
    required this.date,
  });

  final String number;
  final int bookCount;
  final String status;
  final String date;
}

class ShelfScreen extends StatelessWidget {
  const ShelfScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          ShelfListTile(
            leadingIcon: Icons.menu_book_rounded,
            name: strings.text('My Books'),
            onTap: () => _openDestination(context, const _MyBooksScreen()),
          ),
          const SizedBox(height: 14),
          ShelfListTile(
            leadingIcon: Icons.notifications_rounded,
            name: strings.text('Orders'),
            onTap: () => _openDestination(context, const _OrdersScreen()),
          ),
        ],
      ),
    );
  }

  Future<void> _openDestination(BuildContext context, Widget screen) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => screen,
      ),
    );
  }
}

class _MyBooksScreen extends StatelessWidget {
  const _MyBooksScreen();

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(strings.text('My Books'))),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _exampleBooks.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 16,
          mainAxisExtent: 252,
        ),
        itemBuilder: (context, index) {
          final book = _exampleBooks[index];
          return Card(
            clipBehavior: Clip.antiAlias,
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: book.$3,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.menu_book_rounded,
                          color: Colors.white,
                          size: 42,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    strings.text(book.$1),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    book.$2,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OrdersScreen extends StatelessWidget {
  const _OrdersScreen();

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(strings.text('Orders'))),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _exampleOrders.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final order = _exampleOrders[index];
          final statusColor = switch (order.status) {
            'In progress' => const Color(0xFFB36A2E),
            'Sent' => const Color(0xFF426E9B),
            _ => const Color(0xFF4F7852),
          };

          return Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${strings.text('Order')} #${order.number}',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          strings.text(order.status),
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.menu_book_outlined,
                            size: 18,
                            color: colors.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${order.bookCount} ${strings.text('books')}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${strings.text('Order date')}: ${order.date}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
