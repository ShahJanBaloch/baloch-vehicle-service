import 'package:meta/meta.dart';
// Notification Provider

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:baloch_vehicle_service/src/models/notification_model.dart';
import 'package:baloch_vehicle_service/src/repositories/notification_repository.dart';
import 'package:baloch_vehicle_service/src/utils/result.dart';

// Notification State
@immutable
sealed class NotificationState {
  const NotificationState();
}

class NotificationInitial extends NotificationState {
  const NotificationInitial();
}

class NotificationLoading extends NotificationState {
  const NotificationLoading();
}

class NotificationsLoaded extends NotificationState {
  const NotificationsLoaded(this.notifications, this.unreadCount);
  final List<Notification> notifications;
  final int unreadCount;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NotificationsLoaded &&
          runtimeType == other.runtimeType &&
          notifications == other.notifications &&
          unreadCount == other.unreadCount;

  @override
  int get hashCode => notifications.hashCode ^ unreadCount.hashCode;
}

class NotificationError extends NotificationState {
  const NotificationError(this.message);
  final String message;
}

// Notification Notifier
class NotificationNotifier extends StateNotifier<NotificationState> {
  NotificationNotifier(this._repository) : super(const NotificationInitial());
  final NotificationRepository _repository;

  Future<void> loadNotifications(String userId,
      {bool unreadOnly = false}) async {
    state = const NotificationLoading();

    var notificationsResult =
        await _repository.getUserNotifications(userId, unreadOnly: unreadOnly);
    var unreadCountResult = await _repository.getUnreadCount(userId);

    var notifications = notificationsResult.dataOrNull ?? [];
    var unreadCount = unreadCountResult.dataOrNull ?? 0;

    state = NotificationsLoaded(notifications, unreadCount);
  }

  Future<Result<void>> markAsRead(String notificationId) async {
    var previousState = state;
    try {
      var result = await _repository.markAsRead(notificationId);
      result.when(
        success: (_) {
          if (previousState is NotificationsLoaded) {
            var updatedNotifications = previousState.notifications.map((n) {
              return n.id == notificationId ? n.copyWith(isRead: true) : n;
            }).toList();
            state = NotificationsLoaded(
                updatedNotifications, previousState.unreadCount - 1);
          }
        },
        failure: (exception) => state = NotificationError(exception.message),
      );
      return result;
    } catch (e, stackTrace) {
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  Future<Result<void>> markAllAsRead(String userId) async {
    try {
      var result = await _repository.markAllAsRead(userId);
      result.when(
        success: (_) {
          if (state is NotificationsLoaded) {
            var updatedNotifications = (state as NotificationsLoaded)
                .notifications
                .map((n) => n.copyWith(isRead: true))
                .toList();
            state = NotificationsLoaded(updatedNotifications, 0);
          }
        },
        failure: (exception) => state = NotificationError(exception.message),
      );
      return result;
    } catch (e, stackTrace) {
      return Result.failure(toAppException(e, stackTrace));
    }
  }
}

// Providers
final notificationStateProvider =
    StateNotifierProvider<NotificationNotifier, NotificationState>((ref) {
  var repository = ref.watch(notificationRepositoryProvider);
  return NotificationNotifier(repository);
});

final userNotificationsProvider = Provider<List<Notification>>((ref) {
  var state = ref.watch(notificationStateProvider);
  return state is NotificationsLoaded ? state.notifications : [];
});

final unreadNotificationCountProvider = Provider<int>((ref) {
  var state = ref.watch(notificationStateProvider);
  return state is NotificationsLoaded ? state.unreadCount : 0;
});

final notificationLoadingProvider = Provider<bool>((ref) {
  var state = ref.watch(notificationStateProvider);
  return state is NotificationLoading;
});
