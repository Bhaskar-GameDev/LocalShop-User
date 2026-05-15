import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../features/notifications/providers/notifications_provider.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../../../shared/widgets/notification_tile.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: ref.read(notificationsProvider.notifier).markAllRead,
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: SafeArea(
        child: notifications.isEmpty
            ? Padding(
                padding: AppSpacing.pagePadding,
                child: const EmptyStateWidget(
                  icon: Icons.notifications_off_outlined,
                  title: 'No notifications',
                  subtitle: 'Order updates and nearby deal alerts will appear here.',
                ),
              )
            : ListView.separated(
                padding: AppSpacing.pagePadding,
                itemCount: notifications.length,
                separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                itemBuilder: (context, index) {
                  final notification = notifications[index];
                  return NotificationTile(
                    notification: notification,
                    onTap: () {
                      ref.read(notificationsProvider.notifier).markRead(
                            notification.id,
                          );
                    },
                  );
                },
              ),
      ),
    );
  }
}
