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
  String? _errorMessage;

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
    final bookingState = ref.read(bookingStateProvider);
    if (bookingState is BookingError) {
      if (mounted) {
        setState(() {
          _errorMessage = bookingState.message;
          _isLoading = false;
        });
      }
      return;
    }

    var bookings = ref.read(userBookingsProvider);
    var records = <ServiceRecord>[];
    for (var b in bookings) {
      final result = await repo.getByBookingId(b.id);
      final error = result.exceptionOrNull;
      if (error != null) {
        _errorMessage = error.message;
        break;
      }
      final record = result.dataOrNull;
      if (record != null) records.add(record);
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
      body: _errorMessage != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_errorMessage!),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () {
                      setState(() {
                        _isLoading = true;
                        _errorMessage = null;
                      });
                      _load();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : _records.isEmpty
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
