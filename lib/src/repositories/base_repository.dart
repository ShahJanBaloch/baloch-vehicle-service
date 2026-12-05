import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/result.dart';
import '../utils/logger.dart';
import '../config/supabase.dart';

abstract class BaseRepository<T> {
  final SupabaseClient _client = SupabaseConfig.client;
  String get tableName;
  T fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toInsertJson(T item);
  Map<String, dynamic> toUpdateJson(T item);

  Future<Result<T>> getById(String id) async => Result.failure(UnknownException(message: 'not implemented'));
  Future<Result<List<T>>> getAll({int page = 1, int limit = 20, String? orderBy, bool ascending = true, Map<String, dynamic>? filters}) async => Result.success(<T>[]);
  Future<Result<int>> getCount({Map<String, dynamic>? filters}) async => Result.success(0);
  Future<Result<T>> insert(T item) async => Result.failure(UnknownException(message: 'not implemented'));
  Future<Result<T>> update(String id, T item) async => Result.failure(UnknownException(message: 'not implemented'));
  Future<Result<void>> delete(String id) async => Result.success(null);
  Future<Result<T>> softDelete(String id, {String statusField = 'status', String statusValue = 'deleted'}) async => Result.failure(UnknownException(message: 'not implemented'));
}