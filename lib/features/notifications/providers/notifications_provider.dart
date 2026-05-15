import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/mock/mock_seed_data.dart';
import '../../../shared/models/app_notification.dart';

class NotificationsNotifier extends Notifier<List<AppNotificationModel>> {
  @override
  List<AppNotificationModel> build() {
    return mockNotifications;
  }

  void markRead(String notificationId) {
    state = [
      for (final item in state)
        if (item.id == notificationId)
          item.copyWith(isRead: true)
        else
          item,
    ];
  }

  void markAllRead() {
    state = [
      for (final item in state) item.copyWith(isRead: true),
    ];
  }

  void addOrderUpdate(String title, String body) {
    state = [
      AppNotificationModel(
        id: 'note_${state.length + 1}',
        title: title,
        body: body,
        timeLabel: 'Now',
        type: AppNotificationType.order,
        isRead: false,
        visualKey: 'flash_sale',
      ),
      ...state,
    ];
  }
}

final notificationsProvider =
    NotifierProvider<NotificationsNotifier, List<AppNotificationModel>>(
  NotificationsNotifier.new,
);

final unreadNotificationCountProvider = Provider<int>((ref) {
  return ref.watch(notificationsProvider).where((item) => !item.isRead).length;
});
