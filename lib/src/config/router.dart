// App Routing Configuration

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:baloch_vehicle_service/src/screens/auth/splash_screen.dart';
import 'package:baloch_vehicle_service/src/screens/auth/onboarding_screen.dart';
import 'package:baloch_vehicle_service/src/screens/auth/login_screen.dart';
import 'package:baloch_vehicle_service/src/screens/auth/register_screen.dart';
import 'package:baloch_vehicle_service/src/screens/auth/forgot_password_screen.dart';
import 'package:baloch_vehicle_service/src/screens/home/home_screen.dart';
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
  var authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/splash',
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final isLoggedIn = authState is AuthAuthenticated;
      var isAuthRoute = state.matchedLocation.startsWith('/auth');
      var isOnboardingRoute = state.matchedLocation == '/onboarding';
      var isSplashRoute = state.matchedLocation == '/splash';

      // Allow splash screen
      if (isSplashRoute) return null;

      // If not logged in and trying to access protected routes
      if (!isLoggedIn && !isAuthRoute && !isOnboardingRoute) {
        return '/auth/login';
      }

      // If logged in and trying to access auth routes
      if (isLoggedIn && isAuthRoute) {
        return '/home';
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
});


