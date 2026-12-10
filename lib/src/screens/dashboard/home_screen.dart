import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'dart:concurrent';
import 'package:baloch_vehicle_service/src/models/booking_model.dart';
import 'package:baloch_vehicle_service/src/models/user_model.dart';
import 'package:baloch_vehicle_service/src/models/vehicle_model.dart';
import 'package:baloch_vehicle_service/src/constants/app_constants.dart';
import 'package:baloch_vehicle_service/src/providers/auth_provider.dart';
import 'package:baloch_vehicle_service/src/providers/booking_provider.dart';
import 'package:baloch_vehicle_service/src/providers/vehicle_provider.dart';
import 'package:baloch_vehicle_service/src/widgets/dashboard/dashboard_layout.dart';
import 'package:baloch_vehicle_service/src/widgets/widgets.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  static const _navItems = [
    DashboardNavItem(
      label: 'Overview',
      path: '/home',
      icon: Icons.grid_view_rounded,
    ),
    DashboardNavItem(
      label: 'My vehicles',
      path: '/vehicles',
      icon: Icons.directions_car_outlined,
    ),
    DashboardNavItem(
      label: 'Book a service',
      path: '/book-service',
      icon: Icons.build_outlined,
    ),
    DashboardNavItem(
      label: 'My appointments',
      path: '/bookings',
      icon: Icons.calendar_month_outlined,
    ),
    DashboardNavItem(
      label: 'Service history',
      path: '/history',
      icon: Icons.history_rounded,
    ),
    DashboardNavItem(
      label: 'Notifications',
      path: '/notifications',
      icon: Icons.notifications_none_rounded,
    ),
    DashboardNavItem(
      label: 'My profile',
      path: '/profile',
      icon: Icons.person_outline_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_loadDashboard());
    });
  }

  Future<void> _loadDashboard() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    await Future.wait<void>([
      ref.read(vehicleStateProvider.notifier).loadVehicles(user.id),
      ref.read(bookingStateProvider.notifier).loadBookings(user.id),
    ]);
  }

  Future<void> _signOut() async {
    final result = await ref.read(authStateProvider.notifier).signOut();
    if (!mounted) return;
    result.when(
      success: (_) => context.go('/auth/login'),
      failure: (error) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final userName = authState is AuthAuthenticated
        ? (authState.profile?.fullName?.trim().isNotEmpty == true
            ? authState.profile!.fullName!.trim()
            : authState.user.displayName)
        : 'there';
    final vehicleState = ref.watch(vehicleStateProvider);
    final bookingState = ref.watch(bookingStateProvider);

    return DashboardLayout(
      title: 'Overview',
      userName: userName,
      currentPath: '/home',
      items: _navItems,
      onSignOut: _signOut,
      child: RefreshIndicator(
        onRefresh: _loadDashboard,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final pageWidth = constraints.maxWidth;
            final padding = pageWidth < 600 ? 18.0 : 30.0;
            return ListView(
              padding: EdgeInsets.all(padding),
              children: [
                _WelcomePanel(
                  userName: userName,
                  onBookService: () => context.go('/book-service'),
                  onAddVehicle: () => context.go('/vehicles/add'),
                ),
                const SizedBox(height: 24),
                const _SectionHeading(
                  title: 'Your service at a glance',
                  subtitle: 'A clear view of your garage and appointments.',
                ),
                const SizedBox(height: 14),
                _DashboardStats(
                  vehicleState: vehicleState,
                  bookingState: bookingState,
                  maxWidth: pageWidth - padding * 2,
                ),
                const SizedBox(height: 28),
                _QuickActions(
                  onBook: () => context.go('/book-service'),
                  onAddVehicle: () => context.go('/vehicles/add'),
                  onBookings: () => context.go('/bookings'),
                ),
                const SizedBox(height: 28),
                LayoutBuilder(
                  builder: (context, sectionConstraints) {
                    if (sectionConstraints.maxWidth >= 900) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _VehiclesSection(
                              state: vehicleState,
                              onRetry: _loadDashboard,
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: _AppointmentsSection(
                              state: bookingState,
                              onRetry: _loadDashboard,
                            ),
                          ),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        _VehiclesSection(
                          state: vehicleState,
                          onRetry: _loadDashboard,
                        ),
                        const SizedBox(height: 20),
                        _AppointmentsSection(
                          state: bookingState,
                          onRetry: _loadDashboard,
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _WelcomePanel extends StatelessWidget {
  const _WelcomePanel({
    required this.userName,
    required this.onBookService,
    required this.onAddVehicle,
  });

  final String userName;
  final VoidCallback onBookService;
  final VoidCallback onAddVehicle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: const Color(0xFF142B45),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -14,
            top: -34,
            child: Icon(
              Icons.directions_car_filled_rounded,
              size: 190,
              color: Colors.white.withValues(alpha: .055),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$greeting, $userName',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Text(
                  'Manage your vehicles and keep every service visit on track.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: .72),
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                children: [
                  FilledButton.icon(
                    onPressed: onBookService,
                    icon: const Icon(Icons.build_outlined, size: 18),
                    label: const Text('Book a service'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF13A89E),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 46),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: onAddVehicle,
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add a vehicle'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(
                          color: Colors.white.withValues(alpha: .35)),
                      minimumSize: const Size(0, 46),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: const Color(0xFF142B45),
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: const Color(0xFF718096),
              ),
        ),
      ],
    );
  }
}

class _DashboardStats extends StatelessWidget {
  const _DashboardStats({
    required this.vehicleState,
    required this.bookingState,
    required this.maxWidth,
  });

  final VehicleState vehicleState;
  final BookingState bookingState;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final vehicleCount = switch (vehicleState) {
      VehicleLoaded(:final vehicles) => vehicles.length,
      _ => null,
    };
    final bookings = switch (bookingState) {
      BookingsLoaded(:final bookings) => bookings,
      _ => null,
    };
    final today = DateUtils.dateOnly(DateTime.now());
    final upcomingCount = bookings
        ?.where(
          (booking) =>
              booking.isActive &&
              !DateUtils.dateOnly(booking.preferredDate).isBefore(today),
        )
        .length;
    final pendingCount = bookings
        ?.where(
          (booking) => booking.status == AppConstants.statusRequested,
        )
        .length;
    final completedCount =
        bookings?.where((booking) => booking.isCompleted).length;
    final columns = maxWidth >= 1100
        ? 4
        : maxWidth >= 620
            ? 2
            : 1;
    const gap = 14.0;
    final cardWidth = (maxWidth - gap * (columns - 1)) / columns;

    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [
        _StatCard(
          width: cardWidth,
          label: 'My vehicles',
          value: vehicleCount?.toString() ?? '—',
          detail: 'Registered in your garage',
          icon: Icons.directions_car_outlined,
          color: const Color(0xFFE7EEF5),
          iconColor: const Color(0xFF294968),
        ),
        _StatCard(
          width: cardWidth,
          label: 'Upcoming services',
          value: upcomingCount?.toString() ?? '—',
          detail: 'Active appointments',
          icon: Icons.calendar_month_outlined,
          color: const Color(0xFFDDF4F1),
          iconColor: const Color(0xFF0B7D75),
        ),
        _StatCard(
          width: cardWidth,
          label: 'Pending requests',
          value: pendingCount?.toString() ?? '—',
          detail: 'Awaiting confirmation',
          icon: Icons.hourglass_top_rounded,
          color: const Color(0xFFFFF1D9),
          iconColor: const Color(0xFF9A6415),
        ),
        _StatCard(
          width: cardWidth,
          label: 'Completed services',
          value: completedCount?.toString() ?? '—',
          detail: 'Finished appointments',
          icon: Icons.task_alt_rounded,
          color: const Color(0xFFE1F4E9),
          iconColor: const Color(0xFF168653),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.width,
    required this.label,
    required this.value,
    required this.detail,
    required this.icon,
    required this.color,
    required this.iconColor,
  });

  final double width;
  final String label;
  final String value;
  final String detail;
  final IconData icon;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: width,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EAF0)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: iconColor, size: 21),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: const Color(0xFF142B45),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF526477),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: const Color(0xFF8A97A6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.onBook,
    required this.onAddVehicle,
    required this.onBookings,
  });

  final VoidCallback onBook;
  final VoidCallback onAddVehicle;
  final VoidCallback onBookings;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          'Quick actions',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: const Color(0xFF142B45),
                fontWeight: FontWeight.w700,
              ),
        ),
        OutlinedButton.icon(
          onPressed: onAddVehicle,
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text('Add vehicle'),
        ),
        OutlinedButton.icon(
          onPressed: onBook,
          icon: const Icon(Icons.build_outlined, size: 18),
          label: const Text('Book service'),
        ),
        OutlinedButton.icon(
          onPressed: onBookings,
          icon: const Icon(Icons.receipt_long_outlined, size: 18),
          label: const Text('View bookings'),
        ),
      ],
    );
  }
}

class _VehiclesSection extends StatelessWidget {
  const _VehiclesSection({required this.state, required this.onRetry});

  final VehicleState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'My vehicles',
      action: TextButton(
        onPressed: () => context.go('/vehicles'),
        child: const Text('View all'),
      ),
      child: switch (state) {
        VehicleLoading() || VehicleInitial() => const _SectionLoading(),
        VehicleError(:final message) =>
          _SectionError(message: message, onRetry: onRetry),
        VehicleLoaded(:final vehicles) when vehicles.isEmpty =>
          const EmptyState(
            icon: Icons.directions_car_outlined,
            title: 'Your garage is ready',
            message: 'Add your first vehicle to keep its service details here.',
          ),
        VehicleLoaded(:final vehicles) => Column(
            children: vehicles
                .take(3)
                .map((vehicle) => _VehicleRow(vehicle: vehicle))
                .toList(),
          ),
        VehicleOperationLoading(:final previousState) =>
          _VehiclesSection(state: previousState, onRetry: onRetry),
      },
    );
  }
}

class _AppointmentsSection extends StatelessWidget {
  const _AppointmentsSection({required this.state, required this.onRetry});

  final BookingState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Upcoming appointments',
      action: TextButton(
        onPressed: () => context.go('/bookings'),
        child: const Text('View all'),
      ),
      child: switch (state) {
        BookingLoading() || BookingInitial() => const _SectionLoading(),
        BookingError(:final message) =>
          _SectionError(message: message, onRetry: onRetry),
        BookingsLoaded(:final bookings) => _upcomingBookings(context, bookings),
        BookingOperationLoading(:final previousState) =>
          _AppointmentsSection(state: previousState, onRetry: onRetry),
        BookingDetailLoaded() => const _SectionLoading(),
      },
    );
  }

  Widget _upcomingBookings(BuildContext context, List<Booking> bookings) {
    final today = DateUtils.dateOnly(DateTime.now());
    final upcoming = bookings
        .where(
          (booking) =>
              booking.isActive &&
              !DateUtils.dateOnly(booking.preferredDate).isBefore(today),
        )
        .toList()
      ..sort((a, b) => a.preferredDate.compareTo(b.preferredDate));
    if (upcoming.isEmpty) {
      return EmptyState(
        icon: Icons.event_available_outlined,
        title: 'No upcoming appointments',
        message: 'When you book a service, its status and date will show here.',
        actionLabel: 'Book a service',
        actionIcon: Icons.add_rounded,
        onAction: () => context.go('/book-service'),
      );
    }

    return Column(
      children: upcoming
          .take(3)
          .map((booking) => _BookingRow(booking: booking))
          .toList(),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
    this.action,
  });

  final String title;
  final Widget child;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE5EAF0)),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: const Color(0xFF142B45),
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              if (action != null) action!,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _SectionLoading extends StatelessWidget {
  const _SectionLoading();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 36),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

class _SectionError extends StatelessWidget {
  const _SectionError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ErrorState(title: 'Could not load this section', message: message),
        TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Try again'),
        ),
      ],
    );
  }
}

class _VehicleRow extends StatelessWidget {
  const _VehicleRow({required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.go('/vehicles/${vehicle.id}'),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFE7EEF5),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.directions_car_outlined,
                color: Color(0xFF294968),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${vehicle.manufacturingYear} ${vehicle.brand} ${vehicle.model}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF172B3A),
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${vehicle.registrationNumber}  ·  ${vehicle.currentMileage} km',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: const Color(0xFF718096),
                        ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFF9AA7B5),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingRow extends StatelessWidget {
  const _BookingRow({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final serviceName =
        booking.serviceCategory?.displayName ?? 'Service appointment';
    final vehicleName = booking.vehicle?.shortDisplay;
    return InkWell(
      onTap: () => context.go('/bookings/${booking.id}'),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFDDF4F1),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.build_outlined,
                color: Color(0xFF0B7D75),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    serviceName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF172B3A),
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${DateFormat('EEE, d MMM').format(booking.preferredDate)}'
                    ' · ${booking.preferredTime}'
                    '${vehicleName == null ? '' : ' · $vehicleName'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: const Color(0xFF718096),
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            StatusBadge(status: booking.status),
          ],
        ),
      ),
    );
  }
}
