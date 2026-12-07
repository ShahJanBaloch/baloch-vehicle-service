import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:baloch_vehicle_service/src/config/supabase.dart';
import 'package:baloch_vehicle_service/src/providers/auth_provider.dart';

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
    final profiles = await client.from('profiles').select('id');
    final vehicles = await client.from('vehicles').select('id');
    final bookingRows = await client
        .from('bookings')
        .select('booking_reference, status, preferred_date')
        .order('created_at', ascending: false)
        .limit(10);

    return _AdminOverview(
      customerCount: profiles.length,
      vehicleCount: vehicles.length,
      bookings: List<Map<String, dynamic>>.from(bookingRows),
    );
  }

  Future<void> _signOut() async {
    final result = await ref.read(authStateProvider.notifier).signOut();
    if (!mounted) {
      return;
    }

    result.when(
      success: (_) => context.go('/admin/login'),
      failure: (error) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Baloch Vehicle Admin'),
        actions: [
          IconButton(
            onPressed: () => setState(() => _overview = _loadOverview()),
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
          IconButton(
            onPressed: _signOut,
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
          ),
        ],
      ),
      body: FutureBuilder<_AdminOverview>(
        future: _overview,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _LoadError(
              message: snapshot.error.toString(),
              onRetry: () => setState(() => _overview = _loadOverview()),
            );
          }

          final overview = snapshot.requireData;
          final theme = Theme.of(context);
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text('Service overview', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 16),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _MetricCard(
                    label: 'Customers',
                    value: overview.customerCount,
                    icon: Icons.people_outline,
                  ),
                  _MetricCard(
                    label: 'Vehicles',
                    value: overview.vehicleCount,
                    icon: Icons.directions_car_outlined,
                  ),
                  _MetricCard(
                    label: 'Latest bookings',
                    value: overview.bookings.length,
                    icon: Icons.calendar_month_outlined,
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Text('Recent bookings', style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              if (overview.bookings.isEmpty)
                const Card(
                  child:
                      ListTile(title: Text('No bookings have been created.')),
                )
              else
                ...overview.bookings.map((booking) {
                  final reference =
                      booking['booking_reference'] as String? ?? 'Booking';
                  final status = booking['status'] as String? ?? 'unknown';
                  final preferredDate =
                      booking['preferred_date'] as String? ?? '';
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.receipt_long_outlined),
                      title: Text(reference),
                      subtitle: Text('Status: $status  •  $preferredDate'),
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final int value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 220,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: theme.colorScheme.primary),
              const SizedBox(height: 12),
              Text('$value', style: theme.textTheme.headlineMedium),
              Text(label, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 12),
            const Text('Could not load admin data'),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

class _AdminOverview {
  const _AdminOverview({
    required this.customerCount,
    required this.vehicleCount,
    required this.bookings,
  });

  final int customerCount;
  final int vehicleCount;
  final List<Map<String, dynamic>> bookings;
}
