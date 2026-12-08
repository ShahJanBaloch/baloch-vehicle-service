// App Routing Configuration

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:baloch_vehicle_service/src/screens/auth/splash_screen.dart';
import 'package:baloch_vehicle_service/src/screens/auth/onboarding_screen.dart';
import 'package:baloch_vehicle_service/src/screens/auth/login_screen.dart';
import 'package:baloch_vehicle_service/src/screens/auth/register_screen.dart';
import 'package:baloch_vehicle_service/src/screens/auth/forgot_password_screen.dart';
import 'package:baloch_vehicle_service/src/screens/auth/admin_login_screen.dart';
import 'package:baloch_vehicle_service/src/screens/admin/admin_dashboard_screen.dart';
import 'package:baloch_vehicle_service/src/screens/admin/admin_management_screen.dart';
import 'package:baloch_vehicle_service/src/screens/dashboard/home_screen.dart';
import 'package:baloch_vehicle_service/src/screens/vehicle/my_vehicles_screen.dart';
import 'package:baloch_vehicle_service/src/screens/vehicle/add_vehicle_screen.dart';
import 'package:baloch_vehicle_service/src/screens/vehicle/vehicle_details_screen.dart';
import 'package:baloch_vehicle_service/src/screens/booking/book_service_screen.dart';
import 'package:baloch_vehicle_service/src/screens/booking/booking_confirmation_screen.dart';
import 'package:baloch_vehicle_service/src/screens/booking/my_bookings_screen.dart';
import 'package:baloch_vehicle_service/src/screens/booking/service_details_tracking_screen.dart';
import 'package:baloch_vehicle_service/src/screens/history/service_history_screen.dart';
import 'package:baloch_vehicle_service/src/screens/notification/notifications_screen.dart';
import 'package:baloch_vehicle_service/src/screens/profile/user_profile_screen.dart';
import 'package:baloch_vehicle_service/src/screens/profile/edit_profile_screen.dart';
import 'package:baloch_vehicle_service/src/screens/profile/change_password_screen.dart';

import 'package:baloch_vehicle_service/src/providers/auth_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authStateListenable =
      ValueNotifier<AuthState>(ref.read(authStateProvider));
  ref.listen<AuthState>(authStateProvider, (_, next) {
    authStateListenable.value = next;
  });

  final router = GoRouter(
    initialLocation: '/splash',
    debugLogDiagnostics: true,
    refreshListenable: authStateListenable,
    redirect: (context, state) {
      final authState = authStateListenable.value;
      final isAuthenticated = authState is AuthAuthenticated;
      final isAdmin = authState is AuthAuthenticated && authState.isAdmin;
      final location = state.matchedLocation;
      final isAdminRoute = location.startsWith('/admin');
      final isAdminLogin = location == '/admin/login';

      if (!isAuthenticated) {
        if (location == '/splash' ||
            location == '/onboarding' ||
            location.startsWith('/auth') ||
            isAdminLogin) {
          return null;
        }
        return isAdminRoute ? '/admin/login' : '/auth/login';
      }

      if (isAdminRoute) {
        if (!isAdmin) {
          return '/home';
        }
        return isAdminLogin ? '/admin/dashboard' : null;
      }

      if (location == '/splash' ||
          location == '/onboarding' ||
          location.startsWith('/auth') ||
          isAdmin) {
        return isAdmin ? '/admin/dashboard' : '/home';
      }

      return null;
    },
    routes: [
      // Splash
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),

      // Onboarding
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),

      // Auth Routes
      GoRoute(
        path: '/auth/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/auth/register',
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/auth/forgot-password',
        name: 'forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/admin/login',
        name: 'admin-login',
        builder: (context, state) => const AdminLoginScreen(),
      ),
      GoRoute(
        path: '/admin/dashboard',
        name: 'admin-dashboard',
        builder: (context, state) => const AdminDashboardScreen(),
      ),
      GoRoute(
        path: '/admin/users',
        name: 'admin-users',
        builder: (context, state) => const AdminManagementScreen(
          section: AdminManagementSection.users,
        ),
      ),
      GoRoute(
        path: '/admin/vehicles',
        name: 'admin-vehicles',
        builder: (context, state) => const AdminManagementScreen(
          section: AdminManagementSection.vehicles,
        ),
      ),
      GoRoute(
        path: '/admin/bookings',
        name: 'admin-bookings',
        builder: (context, state) => AdminManagementScreen(
          section: AdminManagementSection.bookings,
          initialStatus: state.uri.queryParameters['status'],
        ),
      ),

      // Main App Routes (require authentication)
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),

      // Vehicle Routes
      GoRoute(
        path: '/vehicles',
        name: 'vehicles',
        builder: (context, state) => const MyVehiclesScreen(),
      ),
      GoRoute(
        path: '/vehicles/add',
        name: 'add-vehicle',
        builder: (context, state) => const AddVehicleScreen(),
      ),
      GoRoute(
        path: '/vehicles/:vehicleId',
        name: 'vehicle-details',
        builder: (context, state) {
          var vehicleId = state.pathParameters['vehicleId']!;
          return VehicleDetailsScreen(vehicleId: vehicleId);
        },
      ),
      GoRoute(
        path: '/vehicles/:vehicleId/edit',
        name: 'edit-vehicle',
        builder: (context, state) {
          var vehicleId = state.pathParameters['vehicleId']!;
          return AddVehicleScreen(vehicleId: vehicleId);
        },
      ),

      // Booking Routes
      GoRoute(
        path: '/book-service',
        name: 'book-service',
        builder: (context, state) => const BookServiceScreen(),
      ),
      GoRoute(
        path: '/booking/confirmation/:bookingId',
        name: 'booking-confirmation',
        builder: (context, state) {
          var bookingId = state.pathParameters['bookingId']!;
          return BookingConfirmationScreen(bookingId: bookingId);
        },
      ),
      GoRoute(
        path: '/bookings',
        name: 'my-bookings',
        builder: (context, state) => const MyBookingsScreen(),
      ),
      GoRoute(
        path: '/bookings/:bookingId',
        name: 'service-details',
        builder: (context, state) {
          var bookingId = state.pathParameters['bookingId']!;
          return ServiceDetailsTrackingScreen(bookingId: bookingId);
        },
      ),

      // Service History
      GoRoute(
        path: '/history',
        name: 'service-history',
        builder: (context, state) => const ServiceHistoryScreen(),
      ),

      // Notifications
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),

      // Profile Routes
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const UserProfileScreen(),
      ),
      GoRoute(
        path: '/profile/edit',
        name: 'edit-profile',
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/profile/change-password',
        name: 'change-password',
        builder: (context, state) => const ChangePasswordScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Page Not Found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              state.error.toString(),
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => context.go('/home'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );

  ref.onDispose(() {
    router.dispose();
    authStateListenable.dispose();
  });

  return router;
});
