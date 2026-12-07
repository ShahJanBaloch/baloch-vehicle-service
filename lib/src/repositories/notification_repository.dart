import 'package:uuid/uuid.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// Notification Repository

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:baloch_vehicle_service/src/models/notification_model.dart';
import 'package:baloch_vehicle_service/src/utils/result.dart';
import 'package:baloch_vehicle_service/src/utils/logger.dart';
import 'package:baloch_vehicle_service/src/constants/app_constants.dart';
import 'package:baloch_vehicle_service/src/config/supabase.dart';
import 'package:baloch_vehicle_service/src/repositories/base_repository.dart';

class NotificationRepository extends BaseRepository<Notification> {
  @override
  String get tableName => 'notifications';

  @override
  Notification fromJson(Map<String, dynamic> json) =>
      Notification.fromJson(json);

  @override
  Map<String, dynamic> toInsertJson(Notification notification) => {
        'id': notification.id,
        'user_id': notification.userId,
        'title': notification.title,
        'message': notification.message,
        'is_read': notification.isRead,
        'type': notification.type,
        'reference_id': notification.referenceId,
        'metadata': notification.metadata,
        'created_at': notification.createdAt.toIso8601String(),
      };

  @override
  Map<String, dynamic> toUpdateJson(Notification notification) => {
        'is_read': notification.isRead,
      };

  // Get user's notifications
  Future<Result<List<Notification>>> getUserNotifications(String userId,
      {bool unreadOnly = false}) async {
    try {
      AppLogger.database('GET_USER_NOTIFICATIONS', tableName,
          {'user_id': userId, 'unread_only': unreadOnly});
      var query =
          SupabaseConfig.client.from(tableName).select().eq('user_id', userId);

      if (unreadOnly) {
        query = query.eq('is_read', false);
      }

      var response =
          await query.order('created_at', ascending: false).limit(50);

      var notifications = (response as List)
          .map((json) => fromJson(json as Map<String, dynamic>))
          .toList();
      return Result.success(notifications);
    } on PostgrestException catch (e, stackTrace) {
      AppLogger.apiError('GET_USER_NOTIFICATIONS', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(ServerException(
          message: e.message, statusCode: int.tryParse(e.code ?? '')));
    } catch (e, stackTrace) {
      AppLogger.apiError('GET_USER_NOTIFICATIONS', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  // Get unread count
  Future<Result<int>> getUnreadCount(String userId) async {
    try {
      AppLogger.database('GET_UNREAD_COUNT', tableName, {'user_id': userId});
      final response = await SupabaseConfig.client
          .from(tableName)
          .select('id')
          .eq('user_id', userId)
          .eq('is_read', false);
      return Result.success((response as List).length);
    } on PostgrestException catch (e, stackTrace) {
      AppLogger.apiError('GET_UNREAD_COUNT', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(ServerException(
          message: e.message, statusCode: int.tryParse(e.code ?? '')));
    } catch (e, stackTrace) {
      AppLogger.apiError('GET_UNREAD_COUNT', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  // Mark as read
  Future<Result<void>> markAsRead(String notificationId) async {
    try {
      AppLogger.database(
          'MARK_AS_READ', tableName, {'notification_id': notificationId});
      await SupabaseConfig.client
          .from(tableName)
          .update({'is_read': true}).eq('id', notificationId);
      return Result.success(null);
    } on PostgrestException catch (e, stackTrace) {
      AppLogger.apiError('MARK_AS_READ', tableName, e, stackTrace: stackTrace);
      return Result.failure(ServerException(
          message: e.message, statusCode: int.tryParse(e.code ?? '')));
    } catch (e, stackTrace) {
      AppLogger.apiError('MARK_AS_READ', tableName, e, stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  // Mark all as read
  Future<Result<void>> markAllAsRead(String userId) async {
    try {
      AppLogger.database('MARK_ALL_AS_READ', tableName, {'user_id': userId});
      await SupabaseConfig.client
          .from(tableName)
          .update({'is_read': true})
          .eq('user_id', userId)
          .eq('is_read', false);
      return Result.success(null);
    } on PostgrestException catch (e, stackTrace) {
      AppLogger.apiError('MARK_ALL_AS_READ', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(ServerException(
          message: e.message, statusCode: int.tryParse(e.code ?? '')));
    } catch (e, stackTrace) {
      AppLogger.apiError('MARK_ALL_AS_READ', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  // Create notification
  Future<Result<Notification>> createNotification({
    required String userId,
    required String title,
    required String message,
    String? type,
    String? referenceId,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      var notification = Notification(
        id: const Uuid().v4(),
        userId: userId,
        title: title,
        message: message,
        isRead: false,
        type: type,
        referenceId: referenceId,
        metadata: metadata,
        createdAt: DateTime.now(),
      );

      return await insert(notification);
    } catch (e, stackTrace) {
      AppLogger.apiError('CREATE_NOTIFICATION', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  // Create booking confirmation notification
  Future<Result<Notification>> createBookingConfirmation(
      String userId, String bookingReference) async {
    return createNotification(
      userId: userId,
      title: 'Booking Confirmed',
      message: 'Your service booking ($bookingReference) has been confirmed.',
      type: NotificationType.bookingConfirmation,
      referenceId: bookingReference,
    );
  }

  // Create service update notification
  Future<Result<Notification>> createServiceUpdate(
    String userId,
    String bookingReference,
    String status,
  ) async {
    String title;
    String message;
    String type;

    if (status == AppConstants.statusConfirmed) {
      title = 'Booking Confirmed';
      message =
          'Your service booking ($bookingReference) has been confirmed by the service center.';
      type = NotificationType.bookingConfirmed;
    } else if (status == AppConstants.statusVehicleReceived) {
      title = 'Vehicle Received';
      message =
          'Your vehicle has been received for service ($bookingReference).';
      type = NotificationType.vehicleReceived;
    } else if (status == AppConstants.statusInProgress) {
      title = 'Service In Progress';
      message = 'Your vehicle service ($bookingReference) is now in progress.';
      type = NotificationType.serviceInProgress;
    } else if (status == AppConstants.statusCompleted) {
      title = 'Service Completed';
      message = 'Your vehicle service ($bookingReference) has been completed.';
      type = NotificationType.serviceCompleted;
    } else if (status == AppConstants.statusCancelled) {
      title = 'Booking Cancelled';
      message = 'Your service booking ($bookingReference) has been cancelled.';
      type = NotificationType.bookingCancelled;
    } else {
      title = 'Service Update';
      message =
          'Your booking ($bookingReference) status has been updated to $status.';
      type = NotificationType.system;
    }

    return createNotification(
      userId: userId,
      title: title,
      message: message,
      type: type,
      referenceId: bookingReference,
    );
  }

  // Create maintenance reminder
  Future<Result<Notification>> createMaintenanceReminder(
    String userId,
    String vehicleName,
    String serviceType,
  ) async {
    return createNotification(
      userId: userId,
      title: 'Maintenance Reminder',
      message: 'Your $vehicleName is due for $serviceType service.',
      type: NotificationType.maintenanceReminder,
      metadata: {
        'vehicle_name': vehicleName,
        'service_type': serviceType,
      },
    );
  }
}

// Provider
final notificationRepositoryProvider =
    Provider<NotificationRepository>((ref) => NotificationRepository());
