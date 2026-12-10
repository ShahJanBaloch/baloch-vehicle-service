import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';


import 'package:baloch_vehicle_service/src/widgets/widgets.dart';
import 'package:baloch_vehicle_service/src/utils/extensions.dart';
import 'package:baloch_vehicle_service/src/providers/providers.dart';


class BookingConfirmationScreen extends ConsumerWidget {
  const BookingConfirmationScreen({super.key, required this.bookingId});
  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var theme = Theme.of(context);
    var booking = ref.watch(bookingDetailProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                    color: Colors.green.shade100, shape: BoxShape.circle),
                child: Icon(Icons.check_circle,
                    size: 60, color: Colors.green.shade700),
              ),
              const SizedBox(height: 24),
              Text('Booking Confirmed!',
                  style: theme.textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text('Your service booking has been submitted successfully.',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  textAlign: TextAlign.center),
              const SizedBox(height: 32),
              if (booking != null) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _Row(
                            label: 'Booking Ref',
                            value: booking.bookingReference),
                        _Row(
                            label: 'Vehicle',
                            value: (booking.vehicle != null
                                ? '${booking.vehicle!.brand} ${booking.vehicle!.model}'
                                : '-')),
                        _Row(
                            label: 'Service',
                            value:
                                booking.serviceCategory?.categoryName ?? '-'),
                        _Row(
                            label: 'Date',
                            value:
                                '${booking.preferredDate.day}/${booking.preferredDate.month}/${booking.preferredDate.year}'),
                        _Row(label: 'Time', value: booking.preferredTime),
                        _Row(
                            label: 'Status',
                            value: booking.status.capitalizeWords),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 32),
              PrimaryButton(
                  label: 'View My Bookings',
                  onPressed: () => context.go('/bookings')),
              const SizedBox(height: 12),
              SecondaryButton(
                  label: 'Back to Home', onPressed: () => context.go('/home')),
            ],
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          Text(value,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
