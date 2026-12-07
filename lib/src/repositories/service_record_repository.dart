import 'package:uuid/uuid.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// Service Record Repository

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:baloch_vehicle_service/src/models/booking_model.dart';
import 'package:baloch_vehicle_service/src/utils/result.dart';
import 'package:baloch_vehicle_service/src/utils/logger.dart';
import 'package:baloch_vehicle_service/src/config/supabase.dart';
import 'package:baloch_vehicle_service/src/repositories/base_repository.dart';

class ServiceRecordRepository extends BaseRepository<ServiceRecord> {
  @override
  String get tableName => 'service_records';

  @override
  ServiceRecord fromJson(Map<String, dynamic> json) =>
      ServiceRecord.fromJson(json);

  @override
  Map<String, dynamic> toInsertJson(ServiceRecord record) => {
        'id': record.id,
        'booking_id': record.bookingId,
        'vehicle_id': record.vehicleId,
        'service_date': record.serviceDate.toIso8601String().split('T').first,
        'service_description': record.serviceDescription,
        'service_cost': record.serviceCost,
        'mileage_at_service': record.mileageAtService,
        'mechanic_notes': record.mechanicNotes,
        'parts_replaced': record.partsReplaced,
        'next_service_due': record.nextServiceDue,
        'next_service_mileage': record.nextServiceMileage,
        'created_at': record.createdAt.toIso8601String(),
      };

  @override
  Map<String, dynamic> toUpdateJson(ServiceRecord record) => {
        'service_date': record.serviceDate.toIso8601String().split('T').first,
        'service_description': record.serviceDescription,
        'service_cost': record.serviceCost,
        'mileage_at_service': record.mileageAtService,
        'mechanic_notes': record.mechanicNotes,
        'parts_replaced': record.partsReplaced,
        'next_service_due': record.nextServiceDue,
        'next_service_mileage': record.nextServiceMileage,
        'updated_at': DateTime.now().toIso8601String(),
      };

  // Get service records for a vehicle
  Future<Result<List<ServiceRecord>>> getVehicleServiceHistory(
      String vehicleId) async {
    try {
      AppLogger.database(
          'GET_VEHICLE_HISTORY', tableName, {'vehicle_id': vehicleId});
      var response = await SupabaseConfig.client
          .from(tableName)
          .select('''
            *,
            vehicle:vehicles(*),
            booking:bookings(
              *,
              service_category:service_categories(*)
            )
          ''')
          .eq('vehicle_id', vehicleId)
          .order('service_date', ascending: false);

      var records = (response as List)
          .map((json) => fromJson(json as Map<String, dynamic>))
          .toList();
      return Result.success(records);
    } on PostgrestException catch (e, stackTrace) {
      AppLogger.apiError('GET_VEHICLE_HISTORY', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(ServerException(
          message: e.message, statusCode: int.tryParse(e.code ?? '')));
    } catch (e, stackTrace) {
      AppLogger.apiError('GET_VEHICLE_HISTORY', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  // Get service records for a booking
  Future<Result<ServiceRecord?>> getByBookingId(String bookingId) async {
    try {
      AppLogger.database(
          'GET_BY_BOOKING', tableName, {'booking_id': bookingId});
      var response = await SupabaseConfig.client.from(tableName).select('''
            *,
            vehicle:vehicles(*),
            booking:bookings(
              *,
              service_category:service_categories(*)
            )
          ''').eq('booking_id', bookingId).maybeSingle();

      if (response == null) return Result.success(null);
      return Result.success(fromJson(response));
    } on PostgrestException catch (e, stackTrace) {
      AppLogger.apiError('GET_BY_BOOKING', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(ServerException(
          message: e.message, statusCode: int.tryParse(e.code ?? '')));
    } catch (e, stackTrace) {
      AppLogger.apiError('GET_BY_BOOKING', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  // Get user's service history
  Future<Result<List<ServiceRecord>>> getUserServiceHistory(
      String userId) async {
    try {
      AppLogger.database('GET_USER_HISTORY', tableName, {'user_id': userId});
      var response = await SupabaseConfig.client
          .from(tableName)
          .select('''
            *,
            vehicle:vehicles!inner(*),
            booking:bookings(
              *,
              service_category:service_categories(*)
            )
          ''')
          .eq('vehicle.user_id', userId)
          .order('service_date', ascending: false);

      var records = (response as List)
          .map((json) => fromJson(json as Map<String, dynamic>))
          .toList();
      return Result.success(records);
    } on PostgrestException catch (e, stackTrace) {
      AppLogger.apiError('GET_USER_HISTORY', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(ServerException(
          message: e.message, statusCode: int.tryParse(e.code ?? '')));
    } catch (e, stackTrace) {
      AppLogger.apiError('GET_USER_HISTORY', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  // Create service record from completed booking
  Future<Result<ServiceRecord>> createFromBooking({
    required String bookingId,
    required String vehicleId,
    required DateTime serviceDate,
    required String serviceDescription,
    required double serviceCost,
    required int mileageAtService,
    String? mechanicNotes,
    List<String>? partsReplaced,
    String? nextServiceDue,
    int? nextServiceMileage,
  }) async {
    try {
      var record = ServiceRecord(
        id: const Uuid().v4(),
        bookingId: bookingId,
        vehicleId: vehicleId,
        serviceDate: serviceDate,
        serviceDescription: serviceDescription,
        serviceCost: serviceCost,
        mileageAtService: mileageAtService,
        mechanicNotes: mechanicNotes,
        partsReplaced: partsReplaced,
        nextServiceDue: nextServiceDue,
        nextServiceMileage: nextServiceMileage,
        createdAt: DateTime.now(),
      );

      return await insert(record);
    } catch (e, stackTrace) {
      AppLogger.apiError('CREATE_FROM_BOOKING', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  // Get total service cost for a vehicle
  Future<Result<double>> getTotalServiceCost(String vehicleId) async {
    try {
      AppLogger.database(
          'GET_TOTAL_COST', tableName, {'vehicle_id': vehicleId});
      var response = await SupabaseConfig.client
          .from(tableName)
          .select('service_cost')
          .eq('vehicle_id', vehicleId);

      double total = 0;
      for (var row in response as List) {
        total += (row['service_cost'] as num).toDouble();
      }

      return Result.success(total);
    } on PostgrestException catch (e, stackTrace) {
      AppLogger.apiError('GET_TOTAL_COST', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(ServerException(
          message: e.message, statusCode: int.tryParse(e.code ?? '')));
    } catch (e, stackTrace) {
      AppLogger.apiError('GET_TOTAL_COST', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  // Get upcoming service reminders
  Future<Result<List<ServiceRecord>>> getUpcomingServices(String userId) async {
    try {
      AppLogger.database(
          'GET_UPCOMING_SERVICES', tableName, {'user_id': userId});
      var today = DateTime.now().toIso8601String().split('T').first;
      var response = await SupabaseConfig.client
          .from(tableName)
          .select('''
            *,
            vehicle:vehicles!inner(*),
            booking:bookings(
              *,
              service_category:service_categories(*)
            )
          ''')
          .eq('vehicle.user_id', userId)
          .not('next_service_due', 'is', null)
          .gte('next_service_due', today)
          .order('next_service_due', ascending: true);

      var records = (response as List)
          .map((json) => fromJson(json as Map<String, dynamic>))
          .toList();
      return Result.success(records);
    } catch (e, stackTrace) {
      AppLogger.apiError('GET_UPCOMING_SERVICES', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }
}

// Provider
final serviceRecordRepositoryProvider =
    Provider<ServiceRecordRepository>((ref) => ServiceRecordRepository());
