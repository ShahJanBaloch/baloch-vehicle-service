import 'dart:async';

import 'package:meta/meta.dart';
// Auth Provider - Authentication State Management

import 'package:supabase_flutter/supabase_flutter.dart' as supa;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:baloch_vehicle_service/src/models/user_model.dart';
import 'package:baloch_vehicle_service/src/repositories/user_repository.dart';
import 'package:baloch_vehicle_service/src/utils/result.dart';
import 'package:baloch_vehicle_service/src/utils/logger.dart';
import 'package:baloch_vehicle_service/src/config/supabase.dart';

// Auth State
@immutable
sealed class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(
    this.user, {
    this.profile,
    this.isAdmin = false,
  });
  final User user;
  final UserProfile? profile;
  final bool isAdmin;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthAuthenticated &&
          runtimeType == other.runtimeType &&
          user == other.user &&
          profile == other.profile &&
          isAdmin == other.isAdmin;

  @override
  int get hashCode => Object.hash(user, profile, isAdmin);
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated([this.errorMessage]);
  final String? errorMessage;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthUnauthenticated &&
          runtimeType == other.runtimeType &&
          errorMessage == other.errorMessage;

  @override
  int get hashCode => errorMessage.hashCode;
}

class AuthError extends AuthState {
  const AuthError(this.message);
  final String message;
}

// Auth Notifier
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._userRepository) : super(const AuthInitial()) {
    _authSubscription =
        SupabaseConfig.client.auth.onAuthStateChange.listen(_onAuthStateChange);
    _init();
  }
  final UserRepository _userRepository;
  late final StreamSubscription<supa.AuthState> _authSubscription;
  bool _isAuthenticating = false;

  Future<void> _init() async {
    var session = SupabaseConfig.client.auth.currentSession;
    if (session != null) {
      await _loadUserProfile(session.user.id);
    } else if (state is AuthInitial) {
      state = const AuthUnauthenticated();
    }
  }

  void _onAuthStateChange(supa.AuthState event) {
    var session = event.session;
    if (session != null) {
      if (_isAuthenticating) {
        return;
      }
      unawaited(_loadUserProfile(session.user.id));
    } else {
      state = const AuthUnauthenticated();
    }
  }

  Future<Result<UserProfile>> _loadUserProfile(
    String userId, {
    bool requireAdmin = false,
  }) async {
    state = const AuthLoading();
    final authUser = SupabaseConfig.client.auth.currentUser;
    if (authUser == null || authUser.id != userId) {
      state = const AuthUnauthenticated();
      return Result.failure(
        const AuthException(message: 'Authentication session changed'),
      );
    }

    var result = await _userRepository.getCurrentUserProfile();
    if (result.exceptionOrNull?.code == 'PGRST116') {
      final metadata = authUser.userMetadata ?? const <String, dynamic>{};
      result = await _userRepository.ensureProfileForSignedInUser(
        userId: authUser.id,
        email: authUser.email ?? '',
        fullName: metadata['full_name']?.toString() ?? '',
        phone: metadata['phone']?.toString(),
      );
    }

    return result.when(
      success: (profile) {
        final currentAuthUser = SupabaseConfig.client.auth.currentUser;
        if (currentAuthUser?.id != userId) {
          state = const AuthUnauthenticated();
          return Result.failure(
            const AuthException(message: 'Authentication session changed'),
          );
        }
        final isAdmin = currentAuthUser?.appMetadata['role'] == 'admin';
        if (requireAdmin && !isAdmin) {
          state = const AuthUnauthenticated();
          return Result.failure(
            const AuthException(
              message: 'This account signed in, but it does not have the '
                  'administrator role. Assign app_metadata.role = admin to '
                  'this exact Supabase Auth user, then sign in again.',
            ),
          );
        }

        var user = User(
          id: profile.id,
          email: profile.email,
          fullName: profile.fullName,
          phone: profile.phone,
          avatarUrl: profile.avatarUrl,
          createdAt: profile.createdAt,
          updatedAt: profile.updatedAt,
        );
        state = AuthAuthenticated(
          user,
          profile: profile,
          isAdmin: isAdmin,
        );
        return Result.success(profile);
      },
      failure: (exception) {
        state = AuthUnauthenticated(exception.message);
        return Result.failure(exception);
      },
    );
  }

  // Sign up with email and password
  Future<Result<User>> signUp({
    required String email,
    required String password,
    required String fullName,
    String? phone,
  }) async {
    state = const AuthLoading();
    _isAuthenticating = true;
    try {
      AppLogger.auth('SIGN_UP', email: email);
      var response = await SupabaseConfig.client.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': fullName, 'phone': phone},
      );

      var authUser = response.user;
      if (authUser == null) {
        state = const AuthUnauthenticated();
        return Result.failure(
          const AuthException(message: 'Supabase did not return a user'),
        );
      }

      var user = User(
        id: authUser.id,
        email: authUser.email ?? email,
        fullName: fullName,
        phone: phone,
        createdAt: DateTime.parse(authUser.createdAt),
      );

      if (response.session == null) {
        state = const AuthUnauthenticated();
        return Result.success(user);
      }

      var profileResult = await _loadUserProfile(authUser.id);
      if (profileResult.isFailure) {
        await SupabaseConfig.client.auth.signOut();
      }
      return profileResult.map((_) => user);
    } on supa.AuthException catch (e, stackTrace) {
      AppLogger.apiError('SIGN_UP', 'auth', e, stackTrace: stackTrace);
      state = AuthUnauthenticated(e.message);
      return Result.failure(AuthException(message: e.message));
    } catch (e, stackTrace) {
      AppLogger.apiError('SIGN_UP', 'auth', e, stackTrace: stackTrace);
      var exception = toAppException(e, stackTrace);
      state = AuthUnauthenticated(exception.message);
      return Result.failure(exception);
    } finally {
      _isAuthenticating = false;
    }
  }

  // Sign in with email and password
  Future<Result<User>> signIn({
    required String email,
    required String password,
    bool requireAdmin = false,
  }) async {
    state = const AuthLoading();
    _isAuthenticating = true;
    try {
      AppLogger.auth('SIGN_IN', email: email);
      var response = await SupabaseConfig.client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      var authUser = response.user;
      if (authUser == null) {
        state = const AuthUnauthenticated();
        return Result.failure(
          const AuthException(message: 'Supabase did not return a user'),
        );
      }

      var profileResult = await _loadUserProfile(
        authUser.id,
        requireAdmin: requireAdmin,
      );
      var profile = profileResult.dataOrNull;
      if (profile == null) {
        if (SupabaseConfig.client.auth.currentSession != null) {
          await SupabaseConfig.client.auth.signOut();
        }
        state = const AuthUnauthenticated();
        return Result.failure(
          profileResult.exceptionOrNull ??
              const UnknownException(message: 'Could not load user profile'),
        );
      }

      return Result.success(
        User(
          id: profile.id,
          email: profile.email,
          fullName: profile.fullName,
          phone: profile.phone,
          avatarUrl: profile.avatarUrl,
          createdAt: profile.createdAt,
          updatedAt: profile.updatedAt,
        ),
      );
    } on supa.AuthException catch (e, stackTrace) {
      AppLogger.apiError('SIGN_IN', 'auth', e, stackTrace: stackTrace);
      final message = e.code == 'email_provider_disabled'
          ? 'Email/password sign-in is disabled for this Supabase project. '
              'Enable the Email provider in Supabase Authentication settings '
              'and try again.'
          : e.message;
      state = AuthUnauthenticated(message);
      return Result.failure(
        AuthException(message: message, code: e.code, originalError: e),
      );
    } catch (e, stackTrace) {
      AppLogger.apiError('SIGN_IN', 'auth', e, stackTrace: stackTrace);
      var exception = toAppException(e, stackTrace);
      state = AuthUnauthenticated(exception.message);
      return Result.failure(exception);
    } finally {
      _isAuthenticating = false;
    }
  }

  // Sign out
  Future<Result<void>> signOut() async {
    try {
      AppLogger.auth('SIGN_OUT');
      await SupabaseConfig.client.auth.signOut();
      state = const AuthUnauthenticated();
      return Result.success(null);
    } on AuthException catch (e, stackTrace) {
      AppLogger.apiError('SIGN_OUT', 'auth', e, stackTrace: stackTrace);
      return Result.failure(e);
    } catch (e, stackTrace) {
      AppLogger.apiError('SIGN_OUT', 'auth', e, stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  // Reset password
  Future<Result<void>> resetPassword(String email) async {
    try {
      AppLogger.auth('RESET_PASSWORD', email: email);
      await SupabaseConfig.client.auth.resetPasswordForEmail(email);
      return Result.success(null);
    } on AuthException catch (e, stackTrace) {
      AppLogger.apiError('RESET_PASSWORD', 'auth', e, stackTrace: stackTrace);
      return Result.failure(e);
    } catch (e, stackTrace) {
      AppLogger.apiError('RESET_PASSWORD', 'auth', e, stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  // Update password
  Future<Result<void>> updatePassword(String newPassword) async {
    try {
      AppLogger.auth('UPDATE_PASSWORD');
      await SupabaseConfig.client.auth
          .updateUser(supa.UserAttributes(password: newPassword));
      return Result.success(null);
    } on AuthException catch (e, stackTrace) {
      AppLogger.apiError('UPDATE_PASSWORD', 'auth', e, stackTrace: stackTrace);
      return Result.failure(e);
    } catch (e, stackTrace) {
      AppLogger.apiError('UPDATE_PASSWORD', 'auth', e, stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  // Update profile
  Future<Result<UserProfile>> updateProfile(UserProfile profile) async {
    try {
      var result = await _userRepository.updateProfile(profile);
      return result.map((updatedProfile) {
        if (state is AuthAuthenticated) {
          var currentState = state as AuthAuthenticated;
          state = AuthAuthenticated(
            currentState.user,
            profile: updatedProfile,
            isAdmin: currentState.isAdmin,
          );
        }
        return updatedProfile;
      });
    } catch (e, stackTrace) {
      AppLogger.apiError('UPDATE_PROFILE', 'user', e, stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  // Upload avatar
  Future<Result<String>> uploadAvatar(String filePath) async {
    try {
      var result = await _userRepository.uploadAvatar(filePath);
      return result.map((url) {
        if (state is AuthAuthenticated) {
          var currentState = state as AuthAuthenticated;
          var updatedProfile = currentState.profile?.copyWith(avatarUrl: url);
          if (updatedProfile != null) {
            state = AuthAuthenticated(
              currentState.user,
              profile: updatedProfile,
              isAdmin: currentState.isAdmin,
            );
          }
        }
        return url;
      });
    } catch (e, stackTrace) {
      AppLogger.apiError('UPLOAD_AVATAR', 'user', e, stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  @override
  void dispose() {
    unawaited(_authSubscription.cancel());
    super.dispose();
  }
}

// Providers
final authStateProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  var userRepository = ref.watch(userRepositoryProvider);
  return AuthNotifier(userRepository);
});

// Convenience providers
final currentUserProvider = Provider<User?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState is AuthAuthenticated ? (authState).user : null;
});

final currentUserProfileProvider = Provider<UserProfile?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState is AuthAuthenticated ? (authState).profile : null;
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState is AuthAuthenticated;
});

final isAdminProvider = Provider<bool>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState is AuthAuthenticated && authState.isAdmin;
});
