import 'package:flutter_test/flutter_test.dart';
import 'package:baloch_vehicle_service/src/utils/auth_error_messages.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supa;

void main() {
  test('explains how to resolve invalid Supabase credentials', () {
    const error = supa.AuthException(
      'Invalid login credentials',
      statusCode: '400',
      code: 'invalid_credentials',
    );

    final message = signInAuthErrorMessage(error);

    expect(message, contains('Supabase project configured in this app'));
    expect(message, contains('set or reset its password'));
    expect(message, isNot(contains('Invalid login credentials')));
  });

  test('preserves unrecognized Supabase sign-in errors', () {
    const error = supa.AuthException(
      'Email not confirmed',
      code: 'email_not_confirmed',
    );

    expect(signInAuthErrorMessage(error), error.message);
  });
}
