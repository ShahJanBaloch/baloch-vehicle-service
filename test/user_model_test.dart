import 'package:flutter_test/flutter_test.dart';

import 'package:baloch_vehicle_service/src/models/user_model.dart';

void main() {
  test('UserProfile parses Supabase snake_case columns', () {
    final profile = UserProfile.fromJson({
      'id': 'e2824de1-ad9c-42bf-ba71-411beaf742cb',
      'email': 'driver@example.com',
      'full_name': 'Test Driver',
      'phone': null,
      'avatar_url': null,
      'address': null,
      'city': null,
      'country': null,
      'date_of_birth': null,
      'created_at': '2026-12-07T12:00:00.000Z',
      'updated_at': null,
    });

    expect(profile.fullName, 'Test Driver');
    expect(profile.email, 'driver@example.com');
    expect(profile.createdAt, DateTime.parse('2026-12-07T12:00:00.000Z'));
    expect(profile.phone, isNull);
    expect(profile.updatedAt, isNull);
  });

  test('User parses Supabase snake_case columns', () {
    final user = User.fromJson({
      'id': 'e2824de1-ad9c-42bf-ba71-411beaf742cb',
      'email': 'driver@example.com',
      'full_name': 'Test Driver',
      'phone': null,
      'avatar_url': null,
      'created_at': '2026-12-07T12:00:00.000Z',
      'updated_at': null,
    });

    expect(user.fullName, 'Test Driver');
    expect(user.createdAt, DateTime.parse('2026-12-07T12:00:00.000Z'));
    expect(user.updatedAt, isNull);
  });
}
