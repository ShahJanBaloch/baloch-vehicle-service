import 'package:postgrest/postgrest.dart';

import 'package:baloch_vehicle_service/src/config/supabase.dart';
import 'package:baloch_vehicle_service/src/utils/logger.dart';
import 'package:baloch_vehicle_service/src/utils/result.dart';

abstract class BaseRepository<T> {
  String get tableName;
  T fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toInsertJson(T item);
  Map<String, dynamic> toUpdateJson(T item);

  Future<Result<T>> getById(String id) async {
    try {
      final response = await SupabaseConfig.client
          .from(tableName)
          .select()
          .eq('id', id)
          .single();
      return Result.success(fromJson(response));
    } on PostgrestException catch (error, stackTrace) {
      AppLogger.apiError('GET_BY_ID', tableName, error, stackTrace: stackTrace);
      return Result.failure(_serverException(error));
    } catch (error, stackTrace) {
      AppLogger.apiError('GET_BY_ID', tableName, error, stackTrace: stackTrace);
      return Result.failure(toAppException(error, stackTrace));
    }
  }

  Future<Result<List<T>>> getAll({
    int page = 1,
    int limit = 20,
    String? orderBy,
    bool ascending = true,
    Map<String, dynamic>? filters,
  }) async {
    if (page < 1 || limit < 1) {
      return Result.failure(
        const ValidationException(message: 'Page and limit must be positive'),
      );
    }

    try {
      var query = SupabaseConfig.client.from(tableName).select();
      for (final filter in filters?.entries ?? <MapEntry<String, dynamic>>[]) {
        query = query.eq(filter.key, filter.value);
      }
      final orderedQuery =
          orderBy == null ? query : query.order(orderBy, ascending: ascending);

      final start = (page - 1) * limit;
      final response = await orderedQuery.range(start, start + limit - 1);
      return Result.success(
        response.map((json) => fromJson(json)).toList(),
      );
    } on PostgrestException catch (error, stackTrace) {
      AppLogger.apiError('GET_ALL', tableName, error, stackTrace: stackTrace);
      return Result.failure(_serverException(error));
    } catch (error, stackTrace) {
      AppLogger.apiError('GET_ALL', tableName, error, stackTrace: stackTrace);
      return Result.failure(toAppException(error, stackTrace));
    }
  }

  Future<Result<int>> getCount({Map<String, dynamic>? filters}) async {
    try {
      var query = SupabaseConfig.client.from(tableName).select('id');
      for (final filter in filters?.entries ?? <MapEntry<String, dynamic>>[]) {
        query = query.eq(filter.key, filter.value);
      }
      final response = await query;
      return Result.success(response.length);
    } on PostgrestException catch (error, stackTrace) {
      AppLogger.apiError('GET_COUNT', tableName, error, stackTrace: stackTrace);
      return Result.failure(_serverException(error));
    } catch (error, stackTrace) {
      AppLogger.apiError('GET_COUNT', tableName, error, stackTrace: stackTrace);
      return Result.failure(toAppException(error, stackTrace));
    }
  }

  Future<Result<T>> insert(T item) async {
    try {
      final response = await SupabaseConfig.client
          .from(tableName)
          .insert(toInsertJson(item))
          .select()
          .single();
      return Result.success(fromJson(response));
    } on PostgrestException catch (error, stackTrace) {
      AppLogger.apiError('INSERT', tableName, error, stackTrace: stackTrace);
      return Result.failure(_serverException(error));
    } catch (error, stackTrace) {
      AppLogger.apiError('INSERT', tableName, error, stackTrace: stackTrace);
      return Result.failure(toAppException(error, stackTrace));
    }
  }

  Future<Result<T>> update(String id, T item) async {
    try {
      final response = await SupabaseConfig.client
          .from(tableName)
          .update(toUpdateJson(item))
          .eq('id', id)
          .select()
          .single();
      return Result.success(fromJson(response));
    } on PostgrestException catch (error, stackTrace) {
      AppLogger.apiError('UPDATE', tableName, error, stackTrace: stackTrace);
      return Result.failure(_serverException(error));
    } catch (error, stackTrace) {
      AppLogger.apiError('UPDATE', tableName, error, stackTrace: stackTrace);
      return Result.failure(toAppException(error, stackTrace));
    }
  }

  Future<Result<void>> delete(String id) async {
    try {
      final deleted = await SupabaseConfig.client
          .from(tableName)
          .delete()
          .eq('id', id)
          .select('id');
      if (deleted.isEmpty) {
        return Result.failure(
          NotFoundException(message: '$tableName record was not found'),
        );
      }
      return Result.success(null);
    } on PostgrestException catch (error, stackTrace) {
      AppLogger.apiError('DELETE', tableName, error, stackTrace: stackTrace);
      return Result.failure(_serverException(error));
    } catch (error, stackTrace) {
      AppLogger.apiError('DELETE', tableName, error, stackTrace: stackTrace);
      return Result.failure(toAppException(error, stackTrace));
    }
  }

  Future<Result<T>> softDelete(
    String id, {
    String statusField = 'status',
    String statusValue = 'deleted',
  }) async {
    try {
      final response = await SupabaseConfig.client
          .from(tableName)
          .update({
            statusField: statusValue,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', id)
          .select()
          .single();
      return Result.success(fromJson(response));
    } on PostgrestException catch (error, stackTrace) {
      AppLogger.apiError('SOFT_DELETE', tableName, error,
          stackTrace: stackTrace);
      return Result.failure(_serverException(error));
    } catch (error, stackTrace) {
      AppLogger.apiError('SOFT_DELETE', tableName, error,
          stackTrace: stackTrace);
      return Result.failure(toAppException(error, stackTrace));
    }
  }

  ServerException _serverException(PostgrestException error) => ServerException(
        message: error.message,
        statusCode: int.tryParse(error.code ?? ''),
        code: error.code,
        originalError: error,
      );
}
