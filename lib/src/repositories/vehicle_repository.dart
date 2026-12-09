import 'package:postgrest/postgrest.dart';
// Vehicle Repository

import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supa;
import 'package:baloch_vehicle_service/src/models/vehicle_model.dart';
import 'package:baloch_vehicle_service/src/utils/logger.dart';
import 'package:baloch_vehicle_service/src/utils/result.dart';
import 'package:baloch_vehicle_service/src/config/supabase.dart';
import 'package:baloch_vehicle_service/src/repositories/base_repository.dart';

class VehicleRepository extends BaseRepository<Vehicle> {
  static String normalizeRegistrationNumber(String registrationNumber) =>
      registrationNumber.toUpperCase().replaceAll(RegExp(r'\s+'), '');

  @override
  String get tableName => 'vehicles';

  @override
  Vehicle fromJson(Map<String, dynamic> json) => Vehicle.fromJson(json);

  @override
  Map<String, dynamic> toInsertJson(Vehicle vehicle) => {
        'id': vehicle.id,
        'user_id': vehicle.userId,
        'vehicle_type': vehicle.vehicleType,
        'brand': vehicle.brand,
        'model': vehicle.model,
        'manufacturing_year': vehicle.manufacturingYear,
        'registration_number':
            normalizeRegistrationNumber(vehicle.registrationNumber),
        'fuel_type': vehicle.fuelType,
        'current_mileage': vehicle.currentMileage,
        'image_url': vehicle.imageUrl,
        'vin': vehicle.vin,
        'color': vehicle.color,
        'engine_size': vehicle.engineSize,
        'transmission_type': vehicle.transmissionType,
        'notes': vehicle.notes,
        'created_at': vehicle.createdAt.toIso8601String(),
      };

  @override
  Map<String, dynamic> toUpdateJson(Vehicle vehicle) => {
        'vehicle_type': vehicle.vehicleType,
        'brand': vehicle.brand,
        'model': vehicle.model,
        'manufacturing_year': vehicle.manufacturingYear,
        'registration_number':
            normalizeRegistrationNumber(vehicle.registrationNumber),
        'fuel_type': vehicle.fuelType,
        'current_mileage': vehicle.currentMileage,
        'image_url': vehicle.imageUrl,
        'vin': vehicle.vin,
        'color': vehicle.color,
        'engine_size': vehicle.engineSize,
        'transmission_type': vehicle.transmissionType,
        'notes': vehicle.notes,
        'updated_at': DateTime.now().toIso8601String(),
      };

  @override
  Future<Result<Vehicle>> insert(Vehicle item) async {
    final registrationNumber =
        normalizeRegistrationNumber(item.registrationNumber);

    if (registrationNumber.isEmpty) {
      return Result.failure(const ValidationException(
        message: 'Registration number is required',
        code: 'VALIDATION',
      ));
    }

    try {
      final duplicate = await SupabaseConfig.client
          .from(tableName)
          .select('id')
          .eq('user_id', item.userId)
          .eq('registration_number', registrationNumber)
          .maybeSingle();
      if (duplicate != null) {
        return Result.failure(ValidationException(
          message:
              'A vehicle with registration number $registrationNumber already exists.',
          code: '23505',
        ));
      }

      final response = await SupabaseConfig.client
          .from(tableName)
          .insert(toInsertJson(item))
          .select()
          .single();
      return Result.success(fromJson(response));
    } on PostgrestException catch (error, stackTrace) {
      AppLogger.apiError('INSERT', tableName, error, stackTrace: stackTrace);
      if (error.code == '23505') {
        return Result.failure(ValidationException(
          message:
              'A vehicle with registration number $registrationNumber already exists.',
          code: error.code,
          originalError: error,
          stackTrace: stackTrace,
        ));
      }
      return Result.failure(ServerException(
        message: error.message,
        code: error.code,
        originalError: error,
        stackTrace: stackTrace,
      ));
    } catch (error, stackTrace) {
      AppLogger.apiError('INSERT', tableName, error, stackTrace: stackTrace);
      return Result.failure(toAppException(error, stackTrace));
    }
  }

  @override
  Future<Result<Vehicle>> update(String id, Vehicle item) async {
    final registrationNumber =
        normalizeRegistrationNumber(item.registrationNumber);

    if (registrationNumber.isEmpty) {
      return Result.failure(const ValidationException(
        message: 'Registration number is required',
        code: 'VALIDATION',
      ));
    }

    try {
      final current = await SupabaseConfig.client
          .from(tableName)
          .select('user_id')
          .eq('id', id)
          .maybeSingle();
      if (current != null) {
        final duplicate = await SupabaseConfig.client
            .from(tableName)
            .select('id')
            .eq('user_id', current['user_id'] as String)
            .eq('registration_number', registrationNumber)
            .neq('id', id)
            .maybeSingle();
        if (duplicate != null) {
          return Result.failure(ValidationException(
            message:
                'A vehicle with registration number $registrationNumber already exists.',
            code: '23505',
          ));
        }
      }

      final response = await SupabaseConfig.client
          .from(tableName)
          .update(toUpdateJson(item))
          .eq('id', id)
          .select()
          .single();
      return Result.success(fromJson(response));
    } on PostgrestException catch (error, stackTrace) {
      AppLogger.apiError('UPDATE', tableName, error, stackTrace: stackTrace);
      if (error.code == '23505') {
        return Result.failure(ValidationException(
          message:
              'A vehicle with registration number $registrationNumber already exists.',
          code: error.code,
          originalError: error,
          stackTrace: stackTrace,
        ));
      }
      return Result.failure(ServerException(
        message: error.message,
        code: error.code,
        originalError: error,
        stackTrace: stackTrace,
      ));
    } catch (error, stackTrace) {
      AppLogger.apiError('UPDATE', tableName, error, stackTrace: stackTrace);
      return Result.failure(toAppException(error, stackTrace));
    }
  }

  // Get user's vehicles
  Future<Result<List<Vehicle>>> getUserVehicles(String userId) async {
    try {
      AppLogger.database('GET_USER_VEHICLES', tableName, {'user_id': userId});
      var response = await SupabaseConfig.client
          .from(tableName)
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      var vehicles = (response as List)
          .map((json) => fromJson(json as Map<String, dynamic>))
          .toList();
      return Result.success(vehicles);
    } on PostgrestException catch (e, stackTrace) {
      AppLogger.apiError('GET_USER_VEHICLES', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(ServerException(
          message: e.message, statusCode: int.tryParse(e.code ?? '')));
    } catch (e, stackTrace) {
      AppLogger.apiError('GET_USER_VEHICLES', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  // Get vehicle by registration number
  Future<Result<Vehicle?>> getByRegistrationNumber(
      String registrationNumber) async {
    try {
      AppLogger.database('GET_BY_REGISTRATION', tableName,
          {'registration_number': registrationNumber});
      var response = await SupabaseConfig.client
          .from(tableName)
          .select()
          .eq('registration_number',
              registrationNumber.toUpperCase().replaceAll(' ', ''))
          .maybeSingle();

      if (response == null) return Result.success(null);
      return Result.success(fromJson(response));
    } on PostgrestException catch (e, stackTrace) {
      AppLogger.apiError('GET_BY_REGISTRATION', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(ServerException(
          message: e.message, statusCode: int.tryParse(e.code ?? '')));
    } catch (e, stackTrace) {
      AppLogger.apiError('GET_BY_REGISTRATION', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  // Upload vehicle image
  Future<Result<String>> uploadVehicleImage(
      String vehicleId, String filePath) async {
    try {
      var user = SupabaseConfig.client.auth.currentUser;
      if (user == null) {
        return Result.failure(
            const AuthException(message: 'User not authenticated'));
      }

      var fileName =
          'vehicles/${user.id}/$vehicleId/${DateTime.now().millisecondsSinceEpoch}.jpg';

      AppLogger.storage('UPLOAD_VEHICLE_IMAGE', fileName,
          bucket: 'vehicle-images');
      await SupabaseConfig.client.storage
          .from('vehicle-images')
          .upload(fileName, filePath);

      var publicUrl = SupabaseConfig.client.storage
          .from('vehicle-images')
          .getPublicUrl(fileName);
      return Result.success(publicUrl);
    } on supa.StorageException catch (e, stackTrace) {
      AppLogger.apiError('UPLOAD_VEHICLE_IMAGE', 'vehicle-images', e,
          stackTrace: stackTrace);
      return Result.failure(ServerException(message: e.message));
    } catch (e, stackTrace) {
      AppLogger.apiError('UPLOAD_VEHICLE_IMAGE', 'vehicle-images', e,
          stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  Future<Result<String>> uploadVehicleImageBytes(
      String vehicleId, Uint8List bytes) async {
    try {
      var user = SupabaseConfig.client.auth.currentUser;
      if (user == null) {
        return Result.failure(
            const AuthException(message: 'User not authenticated'));
      }

      var fileName =
          'vehicles/${user.id}/$vehicleId/${DateTime.now().millisecondsSinceEpoch}.jpg';
      AppLogger.storage('UPLOAD_VEHICLE_IMAGE', fileName,
          bucket: 'vehicle-images');
      await SupabaseConfig.client.storage
          .from('vehicle-images')
          .uploadBinary(fileName, bytes,
              fileOptions: const supa.FileOptions(
                contentType: 'image/jpeg',
                upsert: false,
              ));

      var publicUrl = SupabaseConfig.client.storage
          .from('vehicle-images')
          .getPublicUrl(fileName);
      return Result.success(publicUrl);
    } on supa.StorageException catch (e, stackTrace) {
      AppLogger.apiError('UPLOAD_VEHICLE_IMAGE', 'vehicle-images', e,
          stackTrace: stackTrace);
      return Result.failure(ServerException(message: e.message));
    } catch (e, stackTrace) {
      AppLogger.apiError('UPLOAD_VEHICLE_IMAGE', 'vehicle-images', e,
          stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  // Delete vehicle image
  Future<Result<void>> deleteVehicleImage(String imageUrl) async {
    try {
      // Extract path from URL
      var uri = Uri.parse(imageUrl);
      var pathSegments = uri.pathSegments;
      var bucketIndex = pathSegments.indexOf('vehicle-images');
      if (bucketIndex == -1) return Result.success(null);

      var filePath = pathSegments.sublist(bucketIndex + 1).join('/');

      AppLogger.storage('DELETE_VEHICLE_IMAGE', filePath,
          bucket: 'vehicle-images');
      await SupabaseConfig.client.storage
          .from('vehicle-images')
          .remove([filePath]);
      return Result.success(null);
    } on supa.StorageException catch (e, stackTrace) {
      AppLogger.apiError('DELETE_VEHICLE_IMAGE', 'vehicle-images', e,
          stackTrace: stackTrace);
      return Result.failure(ServerException(message: e.message));
    } catch (e, stackTrace) {
      AppLogger.apiError('DELETE_VEHICLE_IMAGE', 'vehicle-images', e,
          stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }
}

// Provider
final vehicleRepositoryProvider =
    Provider<VehicleRepository>((ref) => VehicleRepository());
