// Data Models using Freezed

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:baloch_vehicle_service/src/utils/extensions.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

@freezed
class User with _$User {
  const factory User({
    required String id,
    required String email,
    required DateTime createdAt,
    String? fullName,
    String? phone,
    String? avatarUrl,
    DateTime? updatedAt,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}

@freezed
class UserProfile with _$UserProfile {
  const factory UserProfile({
    required String id,
    required String email,
    required DateTime createdAt,
    String? fullName,
    String? phone,
    String? avatarUrl,
    String? address,
    String? city,
    String? country,
    DateTime? dateOfBirth,
    DateTime? updatedAt,
  }) = _UserProfile;

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);
}

// Extension for display name
extension UserExtension on User {
  String get displayName =>
      fullName?.isNotEmpty ?? false ? fullName! : email.split('@').first;
  String get initials => displayName.initials;
}
