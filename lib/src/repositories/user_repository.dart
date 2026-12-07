// User Repository

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supa;
import 'package:baloch_vehicle_service/src/models/user_model.dart';
import 'package:baloch_vehicle_service/src/config/supabase.dart';
import 'package:postgrest/postgrest.dart';
import 'package:baloch_vehicle_service/src/utils/result.dart';
import 'package:baloch_vehicle_service/src/utils/logger.dart';
import 'package:baloch_vehicle_service/src/repositories/base_repository.dart';

class UserRepository extends BaseRepository<User> {
  @override
  String get tableName => 'profiles';

  @override
  User fromJson(Map<String, dynamic> json) => User.fromJson(json);

  @override
  Map<String, dynamic> toInsertJson(User user) => {
        'id': user.id,
        'email': user.email,
        'full_name': user.fullName,
        'phone': user.phone,
        'avatar_url': user.avatarUrl,
        'created_at': user.createdAt.toIso8601String(),
      };

  @override
  Map<String, dynamic> toUpdateJson(User user) => {
        'full_name': user.fullName,
        'phone': user.phone,
        'avatar_url': user.avatarUrl,
        'updated_at': DateTime.now().toIso8601String(),
      };

  // Get current user profile
  Future<Result<UserProfile>> getCurrentUserProfile() async {
    try {
      var user = SupabaseConfig.client.auth.currentUser;
      if (user == null) {
        return Result.failure(
            const AuthException(message: 'User not authenticated'));
      }

      AppLogger.database('GET_PROFILE', tableName, {'user_id': user.id});
      var response = await SupabaseConfig.client
          .from(tableName)
          .select()
          .eq('id', user.id)
          .single();

      return Result.success(UserProfile.fromJson(response));
    } on PostgrestException catch (e, stackTrace) {
      AppLogger.apiError('GET_PROFILE', tableName, e, stackTrace: stackTrace);
      return Result.failure(ServerException(
        message: e.code == 'PGRST116'
            ? 'Your profile is missing in Supabase. Apply migration '
                '002_auth_profiles_admin.sql, then sign in again.'
            : e.message,
        code: e.code,
        originalError: e,
      ));
    } catch (e, stackTrace) {
      AppLogger.apiError('GET_PROFILE', tableName, e, stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  Future<Result<UserProfile>> ensureProfileForSignedInUser({
    required String userId,
    required String email,
    required String fullName,
    String? phone,
  }) async {
    try {
      final response = await SupabaseConfig.client
          .from(tableName)
          .upsert(
            {
              'id': userId,
              'email': email,
              'full_name': fullName,
              'phone': phone,
            },
            onConflict: 'id',
          )
          .select()
          .single();
      return Result.success(UserProfile.fromJson(response));
    } on PostgrestException catch (error, stackTrace) {
      AppLogger.apiError('ENSURE_PROFILE', tableName, error,
          stackTrace: stackTrace);
      return Result.failure(ServerException(
        message: error.message,
        code: error.code,
        originalError: error,
      ));
    } catch (error, stackTrace) {
      AppLogger.apiError('ENSURE_PROFILE', tableName, error,
          stackTrace: stackTrace);
      return Result.failure(toAppException(error, stackTrace));
    }
  }

  // Update user profile
  Future<Result<UserProfile>> updateProfile(UserProfile profile) async {
    try {
      var user = SupabaseConfig.client.auth.currentUser;
      if (user == null) {
        return Result.failure(
            const AuthException(message: 'User not authenticated'));
      }

      AppLogger.database('UPDATE_PROFILE', tableName, {'user_id': user.id});
      var response = await SupabaseConfig.client
          .from(tableName)
          .update({
            'full_name': profile.fullName,
            'phone': profile.phone,
            'avatar_url': profile.avatarUrl,
            'address': profile.address,
            'city': profile.city,
            'country': profile.country,
            'date_of_birth':
                profile.dateOfBirth?.toIso8601String().split('T').first,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', user.id)
          .select()
          .single();

      return Result.success(UserProfile.fromJson(response));
    } on PostgrestException catch (e, stackTrace) {
      AppLogger.apiError('UPDATE_PROFILE', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(ServerException(
          message: e.message, statusCode: int.tryParse(e.code ?? '')));
    } catch (e, stackTrace) {
      AppLogger.apiError('UPDATE_PROFILE', tableName, e,
          stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  // Upload avatar
  Future<Result<String>> uploadAvatar(String filePath) async {
    try {
      var user = SupabaseConfig.client.auth.currentUser;
      if (user == null) {
        return Result.failure(
            const AuthException(message: 'User not authenticated'));
      }

      var fileName =
          'avatars/${user.id}/${DateTime.now().millisecondsSinceEpoch}.jpg';

      AppLogger.storage('UPLOAD_AVATAR', fileName, bucket: 'avatars');
      await SupabaseConfig.client.storage
          .from('avatars')
          .upload(fileName, filePath);

      var publicUrl =
          SupabaseConfig.client.storage.from('avatars').getPublicUrl(fileName);
      return Result.success(publicUrl);
    } on supa.StorageException catch (e, stackTrace) {
      AppLogger.apiError('UPLOAD_AVATAR', 'avatars', e, stackTrace: stackTrace);
      return Result.failure(ServerException(message: e.message));
    } catch (e, stackTrace) {
      AppLogger.apiError('UPLOAD_AVATAR', 'avatars', e, stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }
}

// Provider
final userRepositoryProvider =
    Provider<UserRepository>((ref) => UserRepository());
