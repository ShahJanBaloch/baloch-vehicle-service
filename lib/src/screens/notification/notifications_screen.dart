import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:baloch_vehicle_service/src/widgets/widgets.dart';
import 'package:baloch_vehicle_service/src/providers/providers.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      var user = ref.read(currentUserProvider);
      if (user != null) {
        ref.read(notificationStateProvider.notifier).loadNotifications(user.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    var notifications = ref.watch(userNotificationsProvider);
    var unreadCount = ref.watch(unreadNotificationCountProvider);
    var isLoading = ref.watch(notificationLoadingProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: () {
                var user = ref.read(currentUserProvider);
                if (user != null) {
                  ref
                      .read(notificationStateProvider.notifier)
                      .markAllAsRead(user.id);
                }
              },
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: isLoading && notifications.isEmpty
          ? const Center(child: AppLoadingIndicator())
          : notifications.isEmpty
              ? const EmptyState(
                  icon: Icons.notifications_none,
                  title: 'No Notifications',
                  message: 'You\'re all caught up!')
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 80),
                  itemCount: notifications.length,
                  itemBuilder: (context, i) {
                    var n = notifications[i];
                    return NotificationCard(
                      notification: n,
                      onTap: () {
                        if (!n.isRead) {
                          ref
                              .read(notificationStateProvider.notifier)
                              .markAsRead(n.id);
                        }
                      },
                    );
                  },
                ),
    );
  }
}
