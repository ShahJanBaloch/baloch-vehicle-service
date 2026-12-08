import 'package:supabase_flutter/supabase_flutter.dart' as supa;

String signInAuthErrorMessage(supa.AuthException error) {
  switch (error.code) {
    case 'email_provider_disabled':
      return 'Email/password sign-in is disabled for this Supabase project. '
          'Enable the Email provider in Supabase Authentication settings '
          'and try again.';
    case 'invalid_credentials':
      return 'The email or password is incorrect for the Supabase project '
          'configured in this app. Verify that this user exists in that '
          'project and set or reset its password in Supabase Authentication.';
    default:
      return error.message;
  }
}
