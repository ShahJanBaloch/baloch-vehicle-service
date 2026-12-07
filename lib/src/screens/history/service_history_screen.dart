import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:baloch_vehicle_service/src/widgets/widgets.dart';
import 'package:baloch_vehicle_service/src/providers/providers.dart';
import 'package:baloch_vehicle_service/src/repositories/repositories.dart';
import 'package:baloch_vehicle_service/src/models/booking_model.dart';

class ServiceHistoryScreen extends ConsumerStatefulWidget {
  const ServiceHistoryScreen({super.key});

  @override
  ConsumerState<ServiceHistoryScreen> createState() =>
      _ServiceHistoryScreenState();
}

class _ServiceHistoryScreenState extends ConsumerState<ServiceHistoryScreen> {
  List<ServiceRecord> _records = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    var user = ref.read(currentUserProvider);
    if (user == null) {
      setState(() => _isLoading = false);
      return;
    }
    var repo = ref.read(serviceRecordRepositoryProvider);
    // Load completed bookings for this user, then their service records
    await ref.read(bookingStateProvider.notifier).loadBookings(
          user.id,
          status: 'completed',
        );
    var bookings = ref.read(userBookingsProvider);
    var records = <ServiceRecord>[];
    for (var b in bookings) {
      var r = await repo.getByBookingId(b.id);
      if (r.dataOrNull != null) records.add(r.dataOrNull!);
    }
    if (mounted) {
      setState(() {
        _records = records;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: AppLoadingIndicator()));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Service History')),
      body: _records.isEmpty
          ? const EmptyState(
              icon: Icons.history,
              title: 'No Service History',
              message: 'Completed services will appear here.')
          : ListView.builder(
              padding: const EdgeInsets.only(top: 8, bottom: 80),
              itemCount: _records.length,
              itemBuilder: (context, i) =>
                  ServiceHistoryCard(record: _records[i]),
            ),
    );
  }
}
