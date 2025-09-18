import 'package:flutter/material.dart';
import '../services/data_service.dart';
import '../widgets/notification_item.dart';
import '../models/app_notification.dart';
import 'base_screen.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  Future<void> _refreshNotifications() async {
    // Visual refresh only - no actual data reloading
    await Future.delayed(const Duration(milliseconds: 1000));
  }

  Map<String, List<AppNotification>> _groupNotifications(
    List<AppNotification> notifications,
  ) {
    final now = DateTime.now();
    final today = <AppNotification>[];
    final thisWeek = <AppNotification>[];
    final earlier = <AppNotification>[];

    for (final n in notifications) {
      final date = n.createdAt;
      if (date.year == now.year &&
          date.month == now.month &&
          date.day == now.day) {
        today.add(n);
      } else if (date.isAfter(now.subtract(Duration(days: now.weekday)))) {
        thisWeek.add(n);
      } else {
        earlier.add(n);
      }
    }

    final Map<String, List<AppNotification>> grouped = {};
    if (today.isNotEmpty) grouped['Today'] = today;
    if (thisWeek.isNotEmpty) grouped['This Week'] = thisWeek;
    if (earlier.isNotEmpty) grouped['Earlier'] = earlier;
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final notifications = DataService.getNotifications();
    final grouped = _groupNotifications(notifications);

    final List<Widget> items = [];
    grouped.forEach((section, notifs) {
      items.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 0, 8),
          child: Text(
            section,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      );
      items.addAll(notifs.map((n) => NotificationItemWidget(notification: n)));
    });

    return BaseScreen(
      child: RefreshIndicator(
        onRefresh: _refreshNotifications,
        child: ListView(children: items),
      ),
    );
  }
}
