import 'package:flutter_riverpod/flutter_riverpod.dart';
// Booking Repository

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:baloch_vehicle_service/src/models/booking_model.dart';
import 'package:baloch_vehicle_service/src/utils/result.dart';
import 'package:baloch_vehicle_service/src/utils/logger.dart';
import 'package:baloch_vehicle_service/src/constants/app_constants.dart';
import 'package:baloch_vehicle_service/src/config/supabase.dart';
import 'package:baloch_vehicle_service/src/repositories/base_repository.dart';

class BookingRepository extends BaseRepository<Booking> {
  @override
  String get tableName => 'bookings';

  @override
  Booking fromJson(Map<String, dynamic> json) => Booking.fromJson(json);

  @override
  Map<String, dynamic> toInsertJson(Booking booking) => {
        'id': booking.id,
        'user_id': booking.userId,
        'vehicle_id': booking.vehicleId,
        'service_category_id': booking.serviceCategoryId,
        'service_description': booking.serviceDescription,
        'preferred_date':
            booking.preferredDate.toIso8601String().split('T').first,
        'preferred_time': booking.preferredTime,
        'status': booking.status,
        'booking_reference': booking.bookingReference,
        'confirmed_date':
            booking.confirmedDate?.toIso8601String().split('T').first,
        'confirmed_time': booking.confirmedTime,
        'mechanic_notes': booking.mechanicNotes,
        'cancellation_reason': booking.cancellationReason,
        'cancelled_at': booking.cancelledAt?.toIso8601String(),
        'created_at': booking.createdAt.toIso8601String(),
      };

  @override
  Map<String, dynamic> toUpdateJson(Booking booking) => {
        'vehicle_id': booking.vehicleId,
        'service_category_id': booking.serviceCategoryId,
        'service_description': booking.serviceDescription,
        'preferred_date':
            booking.preferredDate.toIso8601String().split('T').first,
        'preferred_time': booking.preferredTime,
        'status': booking.status,
        'confirmed_date':
            booking.confirmedDate?.toIso8601String().split('T').first,
        'confirmed_time': booking.confirmedTime,
        'mechanic_notes': booking.mechanicNotes,
        'cancellation_reason': booking.cancellationReason,
        'cancelled_at': booking.cancelledAt?.toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

  // Get user's bookings
  Future<Result<List<Booking>>> getUserBookings(String userId,
      {String? status}) async {
    try {
      AppLogger.database('GET_USER_BOOKINGS', tableName,
          {'user_id': userId, 'status': status});
      var query = SupabaseConfig.client.from(tableName).select('''
            *,
            vehicle:vehicles(*),
            service_category:service_categories(*),
            service_record:service_records(*)
          ''').eq('user_id', userId);

      if (status != null) {
        query = query.eq('status', status);
      }

      var response = await query.order('created_at', ascending: false);

      var bookings = (response as List)
          .map((json) => fromJson(json as Map<String, dynamic>))
          .toList();
      return Result.success(bookings);
    } on PostgrestException catch (e, stackTrace) {
      AppLogger.apiError('GET_USER_BOOKINGS', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(ServerException(
          message: e.message, statusCode: int.tryParse(e.code ?? '')));
    } catch (e, stackTrace) {
      AppLogger.apiError('GET_USER_BOOKINGS', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  // Get booking by reference
  Future<Result<Booking?>> getByReference(String bookingReference) async {
    try {
      AppLogger.database('GET_BY_REFERENCE', tableName,
          {'booking_reference': bookingReference});
      var response = await SupabaseConfig.client.from(tableName).select('''
            *,
            vehicle:vehicles(*),
            service_category:service_categories(*),
            service_record:service_records(*)
          ''').eq('booking_reference', bookingReference).maybeSingle();

      if (response == null) return Result.success(null);
      return Result.success(fromJson(response));
    } on PostgrestException catch (e, stackTrace) {
      AppLogger.apiError('GET_BY_REFERENCE', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(ServerException(
          message: e.message, statusCode: int.tryParse(e.code ?? '')));
    } catch (e, stackTrace) {
      AppLogger.apiError('GET_BY_REFERENCE', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  // Get booking with relations
  Future<Result<Booking?>> getWithRelations(String bookingId) async {
    try {
      AppLogger.database(
          'GET_WITH_RELATIONS', tableName, {'booking_id': bookingId});
      var response = await SupabaseConfig.client.from(tableName).select('''
            *,
            vehicle:vehicles(*),
            service_category:service_categories(*),
            service_record:service_records(*)
          ''').eq('id', bookingId).maybeSingle();

      if (response == null) return Result.success(null);
      return Result.success(fromJson(response));
    } on PostgrestException catch (e, stackTrace) {
      AppLogger.apiError('GET_WITH_RELATIONS', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(ServerException(
          message: e.message, statusCode: int.tryParse(e.code ?? '')));
    } catch (e, stackTrace) {
      AppLogger.apiError('GET_WITH_RELATIONS', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  // Update booking status
  Future<Result<Booking>> updateStatus(
    String bookingId,
    String status, {
    String? mechanicNotes,
    DateTime? confirmedDate,
    String? confirmedTime,
    String? cancellationReason,
  }) async {
    try {
      var updates = <String, dynamic>{
        'status': status,
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (mechanicNotes != null) updates['mechanic_notes'] = mechanicNotes;
      if (confirmedDate != null) {
        updates['confirmed_date'] =
            confirmedDate.toIso8601String().split('T').first;
      }
      if (confirmedTime != null) updates['confirmed_time'] = confirmedTime;
      if (cancellationReason != null) {
        updates['cancellation_reason'] = cancellationReason;
        updates['cancelled_at'] = DateTime.now().toIso8601String();
      }

      AppLogger.database(
          'UPDATE_STATUS', tableName, {'booking_id': bookingId, ...updates});
      var response = await SupabaseConfig.client
          .from(tableName)
          .update(updates)
          .eq('id', bookingId)
          .select('''
            *,
            vehicle:vehicles(*),
            service_category:service_categories(*),
            service_record:service_records(*)
          ''').single();

      return Result.success(fromJson(response));
    } on PostgrestException catch (e, stackTrace) {
      AppLogger.apiError('UPDATE_STATUS', tableName, e, stackTrace: stackTrace);
      return Result.failure(ServerException(
          message: e.message, statusCode: int.tryParse(e.code ?? '')));
    } catch (e, stackTrace) {
      AppLogger.apiError('UPDATE_STATUS', tableName, e, stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  // Cancel booking
  Future<Result<Booking>> cancelBooking(String bookingId, String reason) async {
    return updateStatus(
      bookingId,
      AppConstants.statusCancelled,
      cancellationReason: reason,
    );
  }

  // Get upcoming bookings
  Future<Result<List<Booking>>> getUpcomingBookings(String userId) async {
    try {
      AppLogger.database(
          'GET_UPCOMING_BOOKINGS', tableName, {'user_id': userId});
      final query = SupabaseConfig.client.from(tableName).select('''
            *,
            vehicle:vehicles(*),
            service_category:service_categories(*),
            service_record:service_records(*)
          ''').eq('user_id', userId).inFilter('status', [
            AppConstants.statusRequested,
            AppConstants.statusConfirmed,
            AppConstants.statusVehicleReceived,
            AppConstants.statusInProgress,
          ]);

      var response = await query.order('preferred_date', ascending: true);

      var bookings = (response as List)
          .map((json) => fromJson(json as Map<String, dynamic>))
          .toList();
      return Result.success(bookings);
    } on PostgrestException catch (e, stackTrace) {
      AppLogger.apiError('GET_UPCOMING_BOOKINGS', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(ServerException(
          message: e.message, statusCode: int.tryParse(e.code ?? '')));
    } catch (e, stackTrace) {
      AppLogger.apiError('GET_UPCOMING_BOOKINGS', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  // Get booking stats
  Future<Result<Map<String, int>>> getBookingStats(String userId) async {
    try {
      AppLogger.database('GET_BOOKING_STATS', tableName, {'user_id': userId});
      var response = await SupabaseConfig.client
          .from(tableName)
          .select('status')
          .eq('user_id', userId);

      var stats = <String, int>{};
      for (var status in AppConstants.bookingStatuses) {
        stats[status] = 0;
      }

      for (var row in response as List) {
        var status = row['status'] as String;
        stats[status] = (stats[status] ?? 0) + 1;
      }

      return Result.success(stats);
    } on PostgrestException catch (e, stackTrace) {
      AppLogger.apiError('GET_BOOKING_STATS', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(ServerException(
          message: e.message, statusCode: int.tryParse(e.code ?? '')));
    } catch (e, stackTrace) {
      AppLogger.apiError('GET_BOOKING_STATS', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }
}

// Provider
final bookingRepositoryProvider =
    Provider<BookingRepository>((ref) => BookingRepository());
