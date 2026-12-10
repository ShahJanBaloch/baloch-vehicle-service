import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:baloch_vehicle_service/src/widgets/widgets.dart';
import 'package:baloch_vehicle_service/src/providers/providers.dart';
import 'package:baloch_vehicle_service/src/models/booking_model.dart';
import 'package:baloch_vehicle_service/src/utils/extensions.dart';
import 'package:baloch_vehicle_service/src/constants/app_constants.dart';



class MyBookingsScreen extends ConsumerStatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  ConsumerState<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends ConsumerState<MyBookingsScreen> {
  String? _filterStatus;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      var user = ref.read(currentUserProvider);
      if (user != null) {
        ref.read(bookingStateProvider.notifier).loadBookings(user.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    var bookingState = ref.watch(bookingStateProvider);
    var bookings = ref.watch(userBookingsProvider);
    var isLoading = ref.watch(bookingLoadingProvider);

    var filtered = _filterStatus == null
        ? bookings
        : bookings.where((b) => b.status == _filterStatus).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('My Bookings')),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                FilterChip(
                    label: const Text('All'),
                    selected: _filterStatus == null,
                    onSelected: (_) => setState(() => _filterStatus = null)),
                const SizedBox(width: 8),
                ...AppConstants.bookingStatuses.map(
                  (s) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                        label: Text(s.capitalizeWords),
                        selected: _filterStatus == s,
                        onSelected: (_) => setState(() => _filterStatus = s)),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: isLoading && filtered.isEmpty
                ? const Center(child: AppLoadingIndicator())
                : bookingState is BookingError
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(bookingState.message),
                            const SizedBox(height: 12),
                            FilledButton(
                              onPressed: () {
                                final user = ref.read(currentUserProvider);
                                if (user != null) {
                                  ref
                                      .read(bookingStateProvider.notifier)
                                      .loadBookings(user.id);
                                }
                              },
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : filtered.isEmpty
                    ? EmptyState(
                        icon: Icons.calendar_month,
                        title: 'No Bookings',
                        message: 'You have no bookings yet.',
                        actionLabel: 'Book Service',
                        onAction: () => context.go('/book-service'))
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 80),
                        itemCount: filtered.length,
                        itemBuilder: (context, i) {
                          var b = filtered[i];
                          return BookingCard(
                            booking: b,
                            onTap: () => context.go('/bookings/${b.id}'),
                            onCancel: b.canCancel
                                ? () => _cancelBooking(context, b)
                                : null,
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/book-service'),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _cancelBooking(BuildContext context, booking) {
    var controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Booking'),
        content: TextField(
            controller: controller,
            decoration: const InputDecoration(labelText: 'Reason (optional)')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('No')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final messenger = ScaffoldMessenger.maybeOf(ctx);
              var result = await ref
                  .read(bookingStateProvider.notifier)
                  .cancelBooking(
                      booking.id,
                      controller.text.trim().isEmpty
                          ? 'Cancelled by user'
                          : controller.text.trim());
              if (!mounted) return;
              messenger?.showSnackBar(
                SnackBar(
                  content:
                      Text(result.isSuccess ? 'Booking cancelled' : 'Failed'),
                ),
              );
            },
            child: const Text('Cancel Booking',
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
