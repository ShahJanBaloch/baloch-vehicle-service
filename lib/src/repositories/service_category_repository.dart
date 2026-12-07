import 'package:flutter_riverpod/flutter_riverpod.dart';
// Service Category Repository

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:baloch_vehicle_service/src/models/booking_model.dart';
import 'package:baloch_vehicle_service/src/utils/result.dart';
import 'package:baloch_vehicle_service/src/utils/logger.dart';
import 'package:baloch_vehicle_service/src/constants/app_constants.dart';
import 'package:baloch_vehicle_service/src/config/supabase.dart';
import 'package:baloch_vehicle_service/src/repositories/base_repository.dart';

class ServiceCategoryRepository extends BaseRepository<ServiceCategory> {
  @override
  String get tableName => 'service_categories';

  @override
  ServiceCategory fromJson(Map<String, dynamic> json) =>
      ServiceCategory.fromJson(json);

  @override
  Map<String, dynamic> toInsertJson(ServiceCategory category) => {
        'id': category.id,
        'category_name': category.categoryName,
        'description': category.description,
        'icon_name': category.iconName,
        'display_order': category.displayOrder ?? 0,
        'is_active': category.isActive ?? true,
      };

  @override
  Map<String, dynamic> toUpdateJson(ServiceCategory category) => {
        'category_name': category.categoryName,
        'description': category.description,
        'icon_name': category.iconName,
        'display_order': category.displayOrder,
        'is_active': category.isActive,
      };

  // Get all active categories
  Future<Result<List<ServiceCategory>>> getActiveCategories() async {
    try {
      AppLogger.database('GET_ACTIVE_CATEGORIES', tableName);
      var response = await SupabaseConfig.client
          .from(tableName)
          .select()
          .eq('is_active', true)
          .order('display_order', ascending: true);

      var categories = (response as List)
          .map((json) => fromJson(json as Map<String, dynamic>))
          .toList();
      return Result.success(categories);
    } on PostgrestException catch (e, stackTrace) {
      AppLogger.apiError('GET_ACTIVE_CATEGORIES', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(ServerException(
          message: e.message, statusCode: int.tryParse(e.code ?? '')));
    } catch (e, stackTrace) {
      AppLogger.apiError('GET_ACTIVE_CATEGORIES', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  // Initialize default categories
  Future<Result<void>> initializeDefaultCategories() async {
    try {
      AppLogger.database('INIT_DEFAULT_CATEGORIES', tableName);

      // Check if categories already exist
      var existing =
          await SupabaseConfig.client.from(tableName).select('id').limit(1);

      if ((existing as List).isNotEmpty) {
        return Result.success(null);
      }

      // Insert default categories
      var categories =
          AppConstants.defaultServiceCategories.asMap().entries.map((entry) {
        var index = entry.key;
        var cat = entry.value;
        return {
          'category_name': cat['name'],
          'description': cat['description'],
          'display_order': index,
          'is_active': true,
        };
      }).toList();

      await SupabaseConfig.client.from(tableName).insert(categories);
      return Result.success(null);
    } on PostgrestException catch (e, stackTrace) {
      AppLogger.apiError('INIT_DEFAULT_CATEGORIES', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(ServerException(
          message: e.message, statusCode: int.tryParse(e.code ?? '')));
    } catch (e, stackTrace) {
      AppLogger.apiError('INIT_DEFAULT_CATEGORIES', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }
}

// Provider
final serviceCategoryRepositoryProvider =
    Provider<ServiceCategoryRepository>((ref) => ServiceCategoryRepository());
