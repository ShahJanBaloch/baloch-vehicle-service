import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:baloch_vehicle_service/src/widgets/widgets.dart';
import 'package:baloch_vehicle_service/src/providers/providers.dart';
import 'package:baloch_vehicle_service/src/utils/extensions.dart';
import 'package:baloch_vehicle_service/src/models/booking_model.dart';
import 'package:baloch_vehicle_service/src/constants/app_constants.dart';



class ServiceDetailsTrackingScreen extends ConsumerStatefulWidget {
  const ServiceDetailsTrackingScreen({super.key, required this.bookingId});
  final String bookingId;

  @override
  ConsumerState<ServiceDetailsTrackingScreen> createState() =>
      _ServiceDetailsTrackingScreenState();
}

class _ServiceDetailsTrackingScreenState
    extends ConsumerState<ServiceDetailsTrackingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(bookingStateProvider.notifier)
          .getBookingDetails(widget.bookingId);
    });
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var booking = ref.watch(bookingDetailProvider);
    if (booking == null) {
      return const Scaffold(body: Center(child: AppLoadingIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: Text(booking.bookingReference)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status timeline
            Text('Service Status',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            ..._buildTimeline(booking.status),
            const SizedBox(height: 24),
            // Booking info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Booking Details',
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 12),
                    _Row(
                        label: 'Vehicle',
                        value: (booking.vehicle != null
                            ? '${booking.vehicle!.brand} ${booking.vehicle!.model}'
                            : '-')),
                    _Row(
                        label: 'Service',
                        value: booking.serviceCategory?.displayName ?? '-'),
                    _Row(
                        label: 'Preferred Date',
                        value:
                            '${booking.preferredDate.day}/${booking.preferredDate.month}/${booking.preferredDate.year}'),
                    _Row(label: 'Preferred Time', value: booking.preferredTime),
                    if (booking.confirmedDate != null)
                      _Row(
                          label: 'Confirmed Date',
                          value:
                              '${booking.confirmedDate!.day}/${booking.confirmedDate!.month}/${booking.confirmedDate!.year}'),
                    if (booking.mechanicNotes != null)
                      _Row(
                          label: 'Mechanic Notes',
                          value: booking.mechanicNotes!),
                  ],
                ),
              ),
            ),
            if (booking.serviceDescription != null &&
                booking.serviceDescription!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Description',
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Text(booking.serviceDescription!,
                          style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
            ],
            if (booking.canCancel) ...[
              const SizedBox(height: 24),
              SecondaryButton(
                label: 'Cancel Booking',
                onPressed: () async {
                  final messenger = ScaffoldMessenger.maybeOf(context);
                  final router = GoRouter.of(context);
                  var result = await ref
                      .read(bookingStateProvider.notifier)
                      .cancelBooking(booking.id, 'Cancelled by user');
                  if (!mounted) return;
                  messenger?.showSnackBar(
                    SnackBar(
                        content:
                            Text(result.isSuccess ? 'Cancelled' : 'Failed')),
                  );
                  if (result.isSuccess) router.go('/bookings');
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _buildTimeline(String currentStatus) {
    var statuses = [
      AppConstants.statusRequested,
      AppConstants.statusConfirmed,
      AppConstants.statusVehicleReceived,
      AppConstants.statusInProgress,
      AppConstants.statusCompleted,
    ];
    var currentIndex = statuses.indexOf(currentStatus);
    var theme = Theme.of(context);
    return statuses.asMap().entries.map((e) {
      var i = e.key;
      var s = e.value;
      var isCompleted =
          i <= currentIndex && currentStatus != AppConstants.statusCancelled;
      var isCurrent = i == currentIndex;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: isCompleted
                      ? theme.colorScheme.primary
                      : theme.colorScheme.surfaceContainerLow,
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: isCompleted
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outlineVariant),
                ),
                child: isCompleted
                    ? Icon(Icons.check,
                        size: 14, color: theme.colorScheme.onPrimary)
                    : null,
              ),
              if (i < statuses.length - 1)
                Container(
                    width: 2,
                    height: 32,
                    color: isCompleted
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outlineVariant),
            ],
          ),
          const SizedBox(width: 12),
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(s.capitalizeWords,
                style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w400,
                    color: isCompleted
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurfaceVariant)),
          ),
        ],
      );
    }).toList();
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
          Flexible(
              child: Text(value,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                  textAlign: TextAlign.right)),
        ],
      ),
    );
  }
}
