import 'package:flutter/material.dart';
import '../../../core/app_state.dart';
import '../../strings/strings.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final list = AppScope.of(context).notifications;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('notifications'))),
      body: list.isEmpty
          ? Center(child: Text(context.tr('no_notifications')))
          : ListView.separated(
              itemCount: list.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final n = list[i];
                return ListTile(
                  leading: CircleAvatar(
                    child: Icon(n.isReturnReminder
                        ? Icons.alarm
                        : Icons.shopping_bag_outlined),
                  ),
                  title: Text(context.tr(n.title)),
                  subtitle: Text(n.body),
                );
              },
            ),
    );
  }
}
