// Booking and Service Models

import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:baloch_vehicle_service/src/models/vehicle_model.dart';
import 'package:baloch_vehicle_service/src/constants/app_constants.dart';
import 'package:baloch_vehicle_service/src/config/theme.dart';
import 'package:baloch_vehicle_service/src/utils/extensions.dart';

part 'booking_model.freezed.dart';
part 'booking_model.g.dart';

@freezed
class ServiceCategory with _$ServiceCategory {
  const factory ServiceCategory({
    required String id,
    required String categoryName,
    String? description,
    String? iconName,
    int? displayOrder,
    bool? isActive,
  }) = _ServiceCategory;

  factory ServiceCategory.fromJson(Map<String, dynamic> json) =>
      _$ServiceCategoryFromJson(json);
}

@freezed
class Booking with _$Booking {
  const factory Booking({
    required String id,
    required String userId,
    required String vehicleId,
    required String serviceCategoryId,
    required DateTime preferredDate,
    required String preferredTime,
    required String status,
    required String bookingReference,
    required DateTime createdAt,
    String? serviceDescription,
    DateTime? confirmedDate,
    String? confirmedTime,
    String? mechanicNotes,
    String? cancellationReason,
    DateTime? cancelledAt,
    DateTime? updatedAt,
    // Relations (populated via joins)
    Vehicle? vehicle,
    ServiceCategory? serviceCategory,
    ServiceRecord? serviceRecord,
  }) = _Booking;

  factory Booking.fromJson(Map<String, dynamic> json) =>
      _$BookingFromJson(json);
}

@freezed
class BookingFormData with _$BookingFormData {
  const factory BookingFormData({
    String? vehicleId,
    String? serviceCategoryId,
    String? serviceDescription,
    DateTime? preferredDate,
    String? preferredTime,
  }) = _BookingFormData;

  factory BookingFormData.fromJson(Map<String, dynamic> json) =>
      _$BookingFormDataFromJson(json);
}

@freezed
class ServiceRecord with _$ServiceRecord {
  const factory ServiceRecord({
    required String id,
    required String bookingId,
    required String vehicleId,
    required DateTime serviceDate,
    required String serviceDescription,
    required double serviceCost,
    required int mileageAtService,
    required DateTime createdAt,
    String? mechanicNotes,
    List<String>? partsReplaced,
    String? nextServiceDue,
    int? nextServiceMileage,
    DateTime? updatedAt,
    // Relations
    Vehicle? vehicle,
    Booking? booking,
  }) = _ServiceRecord;

  factory ServiceRecord.fromJson(Map<String, dynamic> json) =>
      _$ServiceRecordFromJson(json);
}

// Extensions
extension BookingExtension on Booking {
  bool get canCancel {
    return [AppConstants.statusRequested, AppConstants.statusConfirmed]
        .contains(status);
  }

  bool get isActive {
    return [
      AppConstants.statusRequested,
      AppConstants.statusConfirmed,
      AppConstants.statusVehicleReceived,
      AppConstants.statusInProgress,
    ].contains(status);
  }

  bool get isCompleted => status == AppConstants.statusCompleted;

  bool get isCancelled => status == AppConstants.statusCancelled;

  String get statusDisplay => status.capitalizeWords;

  Color get statusColor => status.statusColor;

  Color get statusBackgroundColor => status.statusBackgroundColor;
}

extension ServiceCategoryExtension on ServiceCategory {
  String get displayName => categoryName.capitalizeWords;
}

extension BookingFormDataExtension on BookingFormData {
  bool get isValid {
    return vehicleId != null &&
        serviceCategoryId != null &&
        preferredDate != null &&
        preferredTime != null;
  }

  Map<String, dynamic> toJsonForInsert(String userId) {
    return {
      'user_id': userId,
      'vehicle_id': vehicleId,
      'service_category_id': serviceCategoryId,
      'service_description': serviceDescription,
      'preferred_date': preferredDate!.toIso8601String().split('T').first,
      'preferred_time': preferredTime,
      'status': AppConstants.statusRequested,
      'booking_reference': generateBookingReference(),
    };
  }

  String generateBookingReference() {
    var now = DateTime.now();
    var dateStr =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    var random =
        (now.microsecondsSinceEpoch % 10000).toString().padLeft(4, '0');
    return '${AppConstants.bookingReferencePrefix}$dateStr$random';
  }
}
