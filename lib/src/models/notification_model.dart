// Notification Model

import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_model.freezed.dart';
part 'notification_model.g.dart';

@freezed
class Notification with _$Notification {
  const factory Notification({
    required String id,
    required String userId,
    required String title,
    required String message,
    required bool isRead,
    required DateTime createdAt,
    String? type,
    String? referenceId,
    Map<String, dynamic>? metadata,
  }) = _Notification;

  factory Notification.fromJson(Map<String, dynamic> json) =>
      _$NotificationFromJson(json);
}

@freezed
class NotificationPreferences with _$NotificationPreferences {
  const factory NotificationPreferences({
    required String userId,
    required DateTime createdAt,
    @Default(true) bool bookingConfirmations,
    @Default(true) bool serviceUpdates,
    @Default(true) bool serviceCompletion,
    @Default(true) bool maintenanceReminders,
    @Default(true) bool promotionalOffers,
    @Default(true) bool pushEnabled,
    @Default(true) bool emailEnabled,
    @Default(true) bool smsEnabled,
    DateTime? updatedAt,
  }) = _NotificationPreferences;

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) =>
      _$NotificationPreferencesFromJson(json);
}

// Notification Types
class NotificationType {
  static const String bookingConfirmation = 'booking_confirmation';
  static const String bookingConfirmed = 'booking_confirmed';
  static const String vehicleReceived = 'vehicle_received';
  static const String serviceInProgress = 'service_in_progress';
  static const String serviceCompleted = 'service_completed';
  static const String bookingCancelled = 'booking_cancelled';
  static const String maintenanceReminder = 'maintenance_reminder';
  static const String paymentDue = 'payment_due';
  static const String promotional = 'promotional';
  static const String system = 'system';
}
