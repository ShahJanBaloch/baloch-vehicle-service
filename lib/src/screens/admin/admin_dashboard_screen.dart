import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:baloch_vehicle_service/src/config/supabase.dart';
import 'package:baloch_vehicle_service/src/constants/app_constants.dart';
import 'package:baloch_vehicle_service/src/models/user_model.dart';
import 'package:baloch_vehicle_service/src/providers/auth_provider.dart';
import 'package:baloch_vehicle_service/src/screens/admin/admin_navigation.dart';
import 'package:baloch_vehicle_service/src/widgets/dashboard/dashboard_layout.dart';
import 'package:baloch_vehicle_service/src/widgets/widgets.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  late Future<_AdminOverview> _overview;

  @override
  void initState() {
    super.initState();
    _overview = _loadOverview();
  }

  Future<_AdminOverview> _loadOverview() async {
    final client = SupabaseConfig.client;
    final counts = await Future.wait<int>([
      client.from('profiles').count(),
      client.from('vehicles').count(),
      client.from('bookings').count(),
      client
          .from('bookings')
          .count()
          .eq('status', AppConstants.statusRequested),
      client
          .from('bookings')
          .count()
          .eq('status', AppConstants.statusCompleted),
    ]);
    final bookingRows = await client
        .from('bookings')
        .select('booking_reference, status, preferred_date, created_at')
        .order('created_at', ascending: false)
        .limit(8);

    return _AdminOverview(
      customerCount: counts[0],
      vehicleCount: counts[1],
      bookingCount: counts[2],
      pendingCount: counts[3],
      completedCount: counts[4],
      bookings: List<Map<String, dynamic>>.from(bookingRows),
    );
  }

  void _refresh() {
    setState(() => _overview = _loadOverview());
  }

  Future<void> _signOut() async {
    final result = await ref.read(authStateProvider.notifier).signOut();
    if (!mounted) return;
    result.when(
      success: (_) => context.go('/admin/login'),
      failure: (error) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final adminName = authState is AuthAuthenticated
        ? (authState.profile?.fullName?.trim().isNotEmpty == true
            ? authState.profile!.fullName!.trim()
            : authState.user.displayName)
        : 'Administrator';

    return DashboardLayout(
      title: 'Operations',
      userName: adminName,
      currentPath: '/admin/dashboard',
      items: adminNavigationItems,
      onSignOut: _signOut,
      admin: true,
      child: FutureBuilder<_AdminOverview>(
        future: _overview,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }
          if (snapshot.hasError) {
            return _AdminLoadError(
              message: snapshot.error.toString(),
              onRetry: _refresh,
            );
          }
          return _AdminOverviewContent(
            overview: snapshot.requireData,
            onRefresh: _refresh,
          );
        },
      ),
    );
  }
}

class _AdminOverviewContent extends StatelessWidget {
  const _AdminOverviewContent({
    required this.overview,
    required this.onRefresh,
  });

  final _AdminOverview overview;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final padding = constraints.maxWidth < 600 ? 18.0 : 30.0;
        final columns = constraints.maxWidth >= 1200
            ? 5
            : constraints.maxWidth >= 700
                ? 3
                : 1;
        const gap = 14.0;
        final cardWidth =
            (constraints.maxWidth - padding * 2 - gap * (columns - 1)) /
                columns;

        return ListView(
          padding: EdgeInsets.all(padding),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Administration dashboard',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: const Color(0xFF142B45),
                                  fontWeight: FontWeight.w700,
                                ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Monitor Baloch Vehicle operations and service requests.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: const Color(0xFF718096),
                            ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onRefresh,
                  tooltip: 'Refresh dashboard',
                  icon: const Icon(Icons.refresh_rounded),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                _AdminMetric(
                  width: cardWidth,
                  label: 'Registered users',
                  value: overview.customerCount,
                  icon: Icons.people_outline_rounded,
                  color: const Color(0xFFE7EEF5),
                  iconColor: const Color(0xFF294968),
                  onTap: () => context.go('/admin/users'),
                ),
                _AdminMetric(
                  width: cardWidth,
                  label: 'Vehicles',
                  value: overview.vehicleCount,
                  icon: Icons.directions_car_outlined,
                  color: const Color(0xFFDDF4F1),
                  iconColor: const Color(0xFF0B7D75),
                  onTap: () => context.go('/admin/vehicles'),
                ),
                _AdminMetric(
                  width: cardWidth,
                  label: 'Service bookings',
                  value: overview.bookingCount,
                  icon: Icons.receipt_long_outlined,
                  color: const Color(0xFFF0EBFF),
                  iconColor: const Color(0xFF6D5BD0),
                  onTap: () => context.go('/admin/bookings'),
                ),
                _AdminMetric(
                  width: cardWidth,
                  label: 'Pending requests',
                  value: overview.pendingCount,
                  icon: Icons.hourglass_top_rounded,
                  color: const Color(0xFFFFF1D9),
                  iconColor: const Color(0xFF9A6415),
                  onTap: () => context.go('/admin/bookings?status=requested'),
                ),
                _AdminMetric(
                  width: cardWidth,
                  label: 'Completed services',
                  value: overview.completedCount,
                  icon: Icons.task_alt_rounded,
                  color: const Color(0xFFE1F4E9),
                  iconColor: const Color(0xFF168653),
                  onTap: () => context.go('/admin/bookings?status=completed'),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.all(22),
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Recent service requests',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    color: const Color(0xFF142B45),
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Latest bookings received by the workshop.',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: const Color(0xFF718096)),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${overview.bookings.length} recent',
                        style:
                            Theme.of(context).textTheme.labelMedium?.copyWith(
                                  color: const Color(0xFF718096),
                                ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (overview.bookings.isEmpty)
                    const EmptyState(
                      icon: Icons.inbox_outlined,
                      title: 'No service requests yet',
                      message:
                          'New customer bookings will appear here when received.',
                    )
                  else
                    for (final booking in overview.bookings)
                      _AdminBookingRow(
                        booking: booking,
                        onTap: () => context.go('/admin/bookings'),
                      ),
                  if (overview.bookings.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => context.go('/admin/bookings'),
                        icon: const Icon(Icons.arrow_forward_rounded),
                        label: const Text('Manage all bookings'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AdminMetric extends StatelessWidget {
  const _AdminMetric({
    required this.width,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.iconColor,
    this.onTap,
  });

  final double width;
  final String label;
  final int value;
  final IconData icon;
  final Color color;
  final Color iconColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
      width: width,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE5EAF0)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 14),
          Text(
            value.toString(),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: const Color(0xFF142B45),
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF718096),
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
      ),
    );
  }
}

class _AdminBookingRow extends StatelessWidget {
  const _AdminBookingRow({required this.booking, required this.onTap});

  final Map<String, dynamic> booking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final reference = booking['booking_reference'] as String? ?? 'Booking';
    final status = booking['status'] as String? ?? 'unknown';
    final dateText = booking['preferred_date'] as String?;
    final date = dateText == null ? null : DateTime.tryParse(dateText);

    return InkWell(
      onTap: onTap,
      child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFEAF0F5))),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFE7EEF5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.build_outlined,
              color: Color(0xFF294968),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reference,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFF172B3A),
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  date == null
                      ? 'Service date not provided'
                      : 'Preferred date · ${DateFormat('d MMM yyyy').format(date)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF718096),
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StatusBadge(status: status),
        ],
      ),
      ),
    );
  }
}

class _AdminLoadError extends StatelessWidget {
  const _AdminLoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ErrorState(
            title: 'Could not load operations data',
            message: message,
            actionLabel: 'Retry',
            actionIcon: Icons.refresh_rounded,
            onAction: onRetry,
          ),
        ),
      ),
    );
  }
}

class _AdminOverview {
  const _AdminOverview({
    required this.customerCount,
    required this.vehicleCount,
    required this.bookingCount,
    required this.pendingCount,
    required this.completedCount,
    required this.bookings,
  });

  final int customerCount;
  final int vehicleCount;
  final int bookingCount;
  final int pendingCount;
  final int completedCount;
  final List<Map<String, dynamic>> bookings;
}
