import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:baloch_vehicle_service/src/config/supabase.dart';
import 'package:baloch_vehicle_service/src/utils/logger.dart';
import 'package:baloch_vehicle_service/src/utils/result.dart';

class AdminRecordsPage {
  const AdminRecordsPage({
    required this.rows,
    required this.totalCount,
  });

  final List<Map<String, dynamic>> rows;
  final int totalCount;
}

class AdminRepository {
  static const pageSize = 20;

  Future<AdminRecordsPage> getUsers({
    required int page,
    String search = '',
  }) {
    return _load('ADMIN_USERS', 'profiles', () async {
      final client = SupabaseConfig.client;
      final term = search.trim();
      final searchColumn = term.contains('@') ? 'email' : 'full_name';

      var countQuery = client.from('profiles').count();
      var rowsQuery = client.from('profiles').select(
            'id, full_name, email, phone, address, city, country, created_at',
          );
      if (term.isNotEmpty) {
        countQuery = countQuery.ilike(searchColumn, '%$term%');
        rowsQuery = rowsQuery.ilike(searchColumn, '%$term%');
      }

      final totalCount = await countQuery;
      final rows = await rowsQuery
          .order('created_at', ascending: false)
          .range(page * pageSize, (page + 1) * pageSize - 1);
      return AdminRecordsPage(
        rows: List<Map<String, dynamic>>.from(rows),
        totalCount: totalCount,
      );
    });
  }

  Future<AdminRecordsPage> getVehicles({
    required int page,
    String search = '',
  }) {
    return _load('ADMIN_VEHICLES', 'vehicles', () async {
      final client = SupabaseConfig.client;
      final term = search.trim();

      var countQuery = client.from('vehicles').count();
      var rowsQuery = client.from('vehicles').select(
            'id, user_id, vehicle_type, brand, model, manufacturing_year, '
            'registration_number, fuel_type, current_mileage, vin, color, '
            'engine_size, transmission_type, notes, created_at',
          );
      if (term.isNotEmpty) {
        countQuery = countQuery.ilike('registration_number', '%$term%');
        rowsQuery = rowsQuery.ilike('registration_number', '%$term%');
      }

      final totalCount = await countQuery;
      final rows = List<Map<String, dynamic>>.from(
        await rowsQuery
            .order('created_at', ascending: false)
            .range(page * pageSize, (page + 1) * pageSize - 1),
      );
      final ownerIds = rows.map((row) => row['user_id'] as String).toSet();
      final owners = await _profilesFor(ownerIds.toList());
      final ownersById = {for (final owner in owners) owner['id']: owner};

      return AdminRecordsPage(
        rows: rows
            .map((row) => {
                  ...row,
                  'owner': ownersById[row['user_id']],
                })
            .toList(),
        totalCount: totalCount,
      );
    });
  }

  Future<AdminRecordsPage> getBookings({
    required int page,
    String search = '',
    String? status,
  }) {
    return _load('ADMIN_BOOKINGS', 'bookings', () async {
      final client = SupabaseConfig.client;
      final term = search.trim();

      var countQuery = client.from('bookings').count();
      var rowsQuery = client.from('bookings').select(
            'id, user_id, vehicle_id, service_category_id, '
            'service_description, preferred_date, preferred_time, status, '
            'booking_reference, confirmed_date, confirmed_time, mechanic_notes, '
            'cancellation_reason, created_at',
          );
      if (status != null) {
        countQuery = countQuery.eq('status', status);
        rowsQuery = rowsQuery.eq('status', status);
      }
      if (term.isNotEmpty) {
        countQuery = countQuery.ilike('booking_reference', '%$term%');
        rowsQuery = rowsQuery.ilike('booking_reference', '%$term%');
      }

      final totalCount = await countQuery;
      final rows = List<Map<String, dynamic>>.from(
        await rowsQuery
            .order('created_at', ascending: false)
            .range(page * pageSize, (page + 1) * pageSize - 1),
      );
      final ownerIds = rows.map((row) => row['user_id'] as String).toSet();
      final vehicleIds = rows.map((row) => row['vehicle_id'] as String).toSet();
      final categoryIds =
          rows.map((row) => row['service_category_id'] as String).toSet();
      final related = await Future.wait<List<Map<String, dynamic>>>([
        _profilesFor(ownerIds.toList()),
        _vehiclesFor(vehicleIds.toList()),
        _categoriesFor(categoryIds.toList()),
      ]);
      final ownersById = {for (final row in related[0]) row['id']: row};
      final vehiclesById = {for (final row in related[1]) row['id']: row};
      final categoriesById = {for (final row in related[2]) row['id']: row};

      return AdminRecordsPage(
        rows: rows
            .map((row) => {
                  ...row,
                  'owner': ownersById[row['user_id']],
                  'vehicle': vehiclesById[row['vehicle_id']],
                  'service_category':
                      categoriesById[row['service_category_id']],
                })
            .toList(),
        totalCount: totalCount,
      );
    });
  }

  Future<Result<void>> updateBookingStatus({
    required String bookingId,
    required String status,
    DateTime? confirmedDate,
    String? confirmedTime,
    String? cancellationReason,
  }) async {
    try {
      await SupabaseConfig.client.rpc(
        'admin_update_booking_status',
        params: {
          'p_booking_id': bookingId,
          'p_new_status': status,
          'p_confirmed_date': confirmedDate?.toIso8601String().split('T').first,
          'p_confirmed_time': confirmedTime,
          'p_cancellation_reason': cancellationReason,
        },
      );
      return Result.success(null);
    } on PostgrestException catch (error, stackTrace) {
      AppLogger.apiError(
        'ADMIN_UPDATE_BOOKING_STATUS',
        'bookings',
        error,
        stackTrace: stackTrace,
      );
      return Result.failure(ServerException(
        message: error.code == 'PGRST202'
            ? 'The admin booking-status function is missing from Supabase. '
                'Apply supabase/migrations/004_repair_admin_booking_status_rpc.sql '
                'in the Supabase SQL Editor, then retry.'
            : error.message,
        code: error.code,
        statusCode: int.tryParse(error.code ?? ''),
        originalError: error,
        stackTrace: stackTrace,
      ));
    } catch (error, stackTrace) {
      AppLogger.apiError(
        'ADMIN_UPDATE_BOOKING_STATUS',
        'bookings',
        error,
        stackTrace: stackTrace,
      );
      return Result.failure(toAppException(error, stackTrace));
    }
  }

  Future<List<Map<String, dynamic>>> _profilesFor(List<String> ids) async {
    if (ids.isEmpty) return const [];
    final rows = await SupabaseConfig.client
        .from('profiles')
        .select('id, full_name, email, phone, city, country')
        .inFilter('id', ids);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> _vehiclesFor(List<String> ids) async {
    if (ids.isEmpty) return const [];
    final rows = await SupabaseConfig.client
        .from('vehicles')
        .select(
          'id, vehicle_type, brand, model, manufacturing_year, '
          'registration_number, fuel_type, current_mileage',
        )
        .inFilter('id', ids);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> _categoriesFor(List<String> ids) async {
    if (ids.isEmpty) return const [];
    final rows = await SupabaseConfig.client
        .from('service_categories')
        .select('id, category_name')
        .inFilter('id', ids);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<T> _load<T>(
    String operation,
    String table,
    Future<T> Function() load,
  ) async {
    try {
      return await load();
    } catch (error, stackTrace) {
      AppLogger.apiError(operation, table, error, stackTrace: stackTrace);
      rethrow;
    }
  }
}

final adminRepositoryProvider =
    Provider<AdminRepository>((ref) => AdminRepository());
