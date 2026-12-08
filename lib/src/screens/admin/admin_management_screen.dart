import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:baloch_vehicle_service/src/constants/app_constants.dart';
import 'package:baloch_vehicle_service/src/config/theme.dart';
import 'package:baloch_vehicle_service/src/models/user_model.dart';
import 'package:baloch_vehicle_service/src/providers/auth_provider.dart';
import 'package:baloch_vehicle_service/src/repositories/admin_repository.dart';
import 'package:baloch_vehicle_service/src/screens/admin/admin_booking_status.dart';
import 'package:baloch_vehicle_service/src/screens/admin/admin_navigation.dart';
import 'package:baloch_vehicle_service/src/utils/extensions.dart';
import 'package:baloch_vehicle_service/src/widgets/common/common_widgets.dart';
import 'package:baloch_vehicle_service/src/widgets/dashboard/dashboard_layout.dart';

enum AdminManagementSection { users, vehicles, bookings }

class AdminManagementScreen extends ConsumerStatefulWidget {
  const AdminManagementScreen({
    super.key,
    required this.section,
    this.initialStatus,
  });

  final AdminManagementSection section;
  final String? initialStatus;

  @override
  ConsumerState<AdminManagementScreen> createState() =>
      _AdminManagementScreenState();
}

class _AdminManagementScreenState extends ConsumerState<AdminManagementScreen> {
  final _searchController = TextEditingController();
  Timer? _searchTimer;
  late Future<AdminRecordsPage> _records;
  late String? _statusFilter;
  String _search = '';
  int _page = 0;
  String? _updatingBookingId;

  @override
  void initState() {
    super.initState();
    _statusFilter = AppConstants.bookingStatuses.contains(widget.initialStatus)
        ? widget.initialStatus
        : null;
    _records = _loadRecords();
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<AdminRecordsPage> _loadRecords() {
    final repository = ref.read(adminRepositoryProvider);
    return switch (widget.section) {
      AdminManagementSection.users =>
        repository.getUsers(page: _page, search: _search),
      AdminManagementSection.vehicles =>
        repository.getVehicles(page: _page, search: _search),
      AdminManagementSection.bookings => repository.getBookings(
          page: _page,
          search: _search,
          status: _statusFilter,
        ),
    };
  }

  void _reload({bool resetPage = false}) {
    setState(() {
      if (resetPage) _page = 0;
      _records = _loadRecords();
    });
  }

  void _onSearchChanged(String value) {
    _searchTimer?.cancel();
    _searchTimer = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      setState(() {
        _search = value.trim();
        _page = 0;
        _records = _loadRecords();
      });
    });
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

  Future<void> _updateBooking(
    Map<String, dynamic> booking,
    String nextStatus,
  ) async {
    String? cancellationReason;
    if (nextStatus == AppConstants.statusCancelled) {
      cancellationReason = await _requestCancellationReason();
      if (cancellationReason == null || !mounted) return;
    }

    final bookingId = booking['id'] as String;
    setState(() => _updatingBookingId = bookingId);
    final result = await ref.read(adminRepositoryProvider).updateBookingStatus(
          bookingId: bookingId,
          status: nextStatus,
          confirmedDate: nextStatus == AppConstants.statusConfirmed
              ? DateTime.tryParse(booking['preferred_date'] as String? ?? '')
              : null,
          confirmedTime: nextStatus == AppConstants.statusConfirmed
              ? booking['preferred_time'] as String?
              : null,
          cancellationReason: cancellationReason,
        );
    if (!mounted) return;
    setState(() => _updatingBookingId = null);

    result.when(
      success: (_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Booking ${_statusLabel(nextStatus)}.')),
        );
        _reload(resetPage: true);
      },
      failure: (error) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      ),
    );
  }

  Future<String?> _requestCancellationReason() {
    return showDialog<String>(
      context: context,
      builder: (context) => const _CancellationReasonDialog(),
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
    final title = switch (widget.section) {
      AdminManagementSection.users => 'Customers',
      AdminManagementSection.vehicles => 'Vehicles',
      AdminManagementSection.bookings => 'Service bookings',
    };
    final path = switch (widget.section) {
      AdminManagementSection.users => '/admin/users',
      AdminManagementSection.vehicles => '/admin/vehicles',
      AdminManagementSection.bookings => '/admin/bookings',
    };

    return DashboardLayout(
      title: title,
      userName: adminName,
      currentPath: path,
      items: adminNavigationItems,
      onSignOut: _signOut,
      admin: true,
      child: _buildContent(title),
    );
  }

  Widget _buildContent(String title) {
    final searchHint = switch (widget.section) {
      AdminManagementSection.users => 'Search by name or email',
      AdminManagementSection.vehicles => 'Search by registration number',
      AdminManagementSection.bookings => 'Search by booking reference',
    };
    final description = switch (widget.section) {
      AdminManagementSection.users =>
        'Customer contact information and registration details.',
      AdminManagementSection.vehicles =>
        'Vehicles registered by customers with ownership details.',
      AdminManagementSection.bookings =>
        'Review requests and move each service through its workflow.',
    };

    return FutureBuilder<AdminRecordsPage>(
      future: _records,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: ErrorState(
                  title: 'Could not load $title',
                  message: snapshot.error.toString(),
                  actionLabel: 'Retry',
                  actionIcon: Icons.refresh_rounded,
                  onAction: _reload,
                ),
              ),
            ),
          );
        }

        final page = snapshot.requireData;
        final totalPages = (page.totalCount / AdminRepository.pageSize).ceil();
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: const Color(0xFF142B45),
                                  fontWeight: FontWeight.w700,
                                ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        description,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: const Color(0xFF718096),
                            ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Refresh $title',
                  onPressed: _reload,
                  icon: const Icon(Icons.refresh_rounded),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 360,
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    onSubmitted: (value) {
                      _searchTimer?.cancel();
                      setState(() {
                        _search = value.trim();
                        _page = 0;
                        _records = _loadRecords();
                      });
                    },
                    decoration: InputDecoration(
                      hintText: searchHint,
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              onPressed: () {
                                _searchController.clear();
                                _onSearchChanged('');
                              },
                              icon: const Icon(Icons.close_rounded),
                            ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE5EAF0)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE5EAF0)),
                      ),
                    ),
                  ),
                ),
                if (widget.section == AdminManagementSection.bookings)
                  SizedBox(
                    width: 220,
                    child: DropdownButtonFormField<String>(
                      initialValue: _statusFilter ?? '',
                      decoration: InputDecoration(
                        labelText: 'Booking status',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: [
                        const DropdownMenuItem<String>(
                          value: '',
                          child: Text('All statuses'),
                        ),
                        for (final status in AppConstants.bookingStatuses)
                          DropdownMenuItem<String>(
                            value: status,
                            child: Text(_statusLabel(status)),
                          ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _statusFilter =
                              value == null || value.isEmpty ? null : value;
                          _page = 0;
                          _records = _loadRecords();
                        });
                      },
                    ),
                  ),
                Text(
                  '${page.totalCount} ${page.totalCount == 1 ? 'record' : 'records'}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF718096),
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            if (page.rows.isEmpty)
              const Card(
                color: Colors.white,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: EmptyState(
                    icon: Icons.inbox_outlined,
                    title: 'Nothing to show',
                    message:
                        'No records match the selected search and filters.',
                  ),
                ),
              )
            else
              for (final row in page.rows)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: switch (widget.section) {
                    AdminManagementSection.users => _UserCard(
                        user: row,
                        onTap: () => _showDetails(
                          context,
                          title: _displayName(row),
                          details: _userDetails(row),
                        ),
                      ),
                    AdminManagementSection.vehicles => _VehicleCard(
                        vehicle: row,
                        onTap: () => _showDetails(
                          context,
                          title: '${row['brand'] ?? ''} ${row['model'] ?? ''}',
                          details: _vehicleDetails(row),
                        ),
                      ),
                    AdminManagementSection.bookings => _BookingCard(
                        booking: row,
                        isUpdating: _updatingBookingId == row['id'],
                        onStatusSelected: (status) =>
                            _updateBooking(row, status),
                        onTap: () => _showDetails(
                          context,
                          title: 'Booking ${row['booking_reference'] ?? ''}',
                          details: _bookingDetails(row),
                        ),
                      ),
                  },
                ),
            if (totalPages > 1) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: 'Previous page',
                    onPressed: _page == 0 ? null : () => _changePage(_page - 1),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Text('Page ${_page + 1} of $totalPages'),
                  IconButton(
                    tooltip: 'Next page',
                    onPressed: _page + 1 >= totalPages
                        ? null
                        : () => _changePage(_page + 1),
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }

  void _changePage(int page) {
    setState(() {
      _page = page;
      _records = _loadRecords();
    });
  }

  List<(String, String)> _userDetails(Map<String, dynamic> user) => [
        ('Email', _value(user['email'])),
        ('Phone', _value(user['phone'])),
        ('Address', _value(user['address'])),
        ('City', _value(user['city'])),
        ('Country', _value(user['country'])),
        ('Registered', _date(user['created_at'])),
      ];

  List<(String, String)> _vehicleDetails(Map<String, dynamic> vehicle) {
    final owner = _map(vehicle['owner']);
    return [
      ('Owner', _displayName(owner)),
      ('Email', _value(owner['email'])),
      ('Vehicle type', _value(vehicle['vehicle_type'])),
      ('Registration', _value(vehicle['registration_number'])),
      ('Year', _value(vehicle['manufacturing_year'])),
      ('Fuel', _value(vehicle['fuel_type'])),
      ('Mileage', '${_value(vehicle['current_mileage'])} km'),
      ('VIN', _value(vehicle['vin'])),
      ('Color', _value(vehicle['color'])),
      ('Engine', _value(vehicle['engine_size'])),
      ('Transmission', _value(vehicle['transmission_type'])),
      ('Notes', _value(vehicle['notes'])),
    ];
  }

  List<(String, String)> _bookingDetails(Map<String, dynamic> booking) {
    final owner = _map(booking['owner']);
    final vehicle = _map(booking['vehicle']);
    final category = _map(booking['service_category']);
    return [
      ('Customer', _displayName(owner)),
      ('Email', _value(owner['email'])),
      ('Phone', _value(owner['phone'])),
      ('Vehicle', _vehicleName(vehicle)),
      ('Registration', _value(vehicle['registration_number'])),
      ('Service', _value(category['category_name'])),
      ('Preferred date', _date(booking['preferred_date'])),
      ('Preferred time', _value(booking['preferred_time'])),
      ('Status', _statusLabel(booking['status'] as String? ?? 'unknown')),
      ('Confirmed date', _date(booking['confirmed_date'])),
      ('Confirmed time', _value(booking['confirmed_time'])),
      ('Description', _value(booking['service_description'])),
      ('Mechanic notes', _value(booking['mechanic_notes'])),
      ('Cancellation reason', _value(booking['cancellation_reason'])),
      ('Submitted', _date(booking['created_at'])),
    ];
  }

  Future<void> _showDetails(
    BuildContext context, {
    required String title,
    required List<(String, String)> details,
  }) {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (label, value) in details)
                  if (value != '—')
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 130,
                            child: Text(
                              label,
                              style: const TextStyle(
                                color: Color(0xFF718096),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Expanded(child: Text(value)),
                        ],
                      ),
                    ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  String _displayName(Map<String, dynamic> record) {
    final name = (record['full_name'] as String?)?.trim();
    if (name != null && name.isNotEmpty) return name;
    final email = record['email'] as String? ?? '';
    return email.isEmpty ? 'Customer' : email.split('@').first;
  }

  String _vehicleName(Map<String, dynamic> vehicle) {
    final parts = [
      vehicle['brand'] as String? ?? '',
      vehicle['model'] as String? ?? '',
    ].where((part) => part.isNotEmpty);
    final name = parts.join(' ');
    return name.isEmpty ? 'Vehicle' : name;
  }

  String _value(Object? value) {
    if (value == null || value.toString().trim().isEmpty) return '—';
    return value.toString();
  }

  String _date(Object? value) {
    if (value == null) return '—';
    final date = DateTime.tryParse(value.toString());
    return date == null ? _value(value) : DateFormat('d MMM yyyy').format(date);
  }

  Map<String, dynamic> _map(Object? value) =>
      value is Map<String, dynamic> ? value : const {};
}

class _UserCard extends StatelessWidget {
  const _UserCard({required this.user, required this.onTap});

  final Map<String, dynamic> user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = _recordName(user);
    return _RecordCard(
      icon: Icons.person_outline_rounded,
      title: name,
      subtitle: [
        user['email'] as String? ?? 'No email',
        user['phone'] as String?,
      ].whereType<String>().where((text) => text.isNotEmpty).join(' · '),
      detail: 'Customer since ${_formatDate(user['created_at'])}',
      action: TextButton(
        onPressed: onTap,
        child: const Text('Details'),
      ),
    );
  }
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({required this.vehicle, required this.onTap});

  final Map<String, dynamic> vehicle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final owner = vehicle['owner'] is Map<String, dynamic>
        ? vehicle['owner'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final ownerName = _recordName(owner);
    return _RecordCard(
      icon: Icons.directions_car_outlined,
      title:
          '${vehicle['brand'] ?? 'Vehicle'} ${vehicle['model'] ?? ''} · ${vehicle['manufacturing_year'] ?? ''}',
      subtitle:
          '${vehicle['registration_number'] ?? 'No registration'} · $ownerName',
      detail:
          '${vehicle['fuel_type'] ?? 'Fuel not set'} · ${vehicle['current_mileage'] ?? 0} km',
      action: TextButton(
        onPressed: onTap,
        child: const Text('Details'),
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({
    required this.booking,
    required this.isUpdating,
    required this.onStatusSelected,
    required this.onTap,
  });

  final Map<String, dynamic> booking;
  final bool isUpdating;
  final ValueChanged<String> onStatusSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final owner = booking['owner'] is Map<String, dynamic>
        ? booking['owner'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final vehicle = booking['vehicle'] is Map<String, dynamic>
        ? booking['vehicle'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final category = booking['service_category'] is Map<String, dynamic>
        ? booking['service_category'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final status = booking['status'] as String? ?? 'unknown';
    final nextStatuses = nextAdminBookingStatuses(status);
    final preferredDate = DateTime.tryParse(
      booking['preferred_date'] as String? ?? '',
    );

    return _RecordCard(
      icon: Icons.build_outlined,
      title: booking['booking_reference'] as String? ?? 'Service booking',
      subtitle:
          '${_recordName(owner)} · ${_vehicleLabel(vehicle)} · ${category['category_name'] ?? 'Service'}',
      detail: preferredDate == null
          ? 'Preferred date not available'
          : 'Preferred ${DateFormat('d MMM yyyy').format(preferredDate)} · ${booking['preferred_time'] ?? ''}',
      onTap: onTap,
      action: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StatusPill(status: status),
          const SizedBox(width: 8),
          if (isUpdating)
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else if (nextStatuses.isNotEmpty)
            PopupMenuButton<String>(
              tooltip: 'Update booking status',
              onSelected: onStatusSelected,
              itemBuilder: (context) => [
                for (final nextStatus in nextStatuses)
                  PopupMenuItem(
                    value: nextStatus,
                    child: Text(_actionLabel(nextStatus)),
                  ),
              ],
              child: const Icon(
                Icons.more_horiz_rounded,
                color: Color(0xFF294968),
              ),
            ),
        ],
      ),
    );
  }
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.detail,
    required this.action,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String detail;
  final Widget action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: Color(0xFFE5EAF0)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFE7EEF5),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: const Color(0xFF294968)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: const Color(0xFF142B45),
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: const Color(0xFF53677D),
                          ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      detail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: const Color(0xFF8794A3),
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              action,
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = status.statusColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: status.statusBackgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _statusLabel(status),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _CancellationReasonDialog extends StatefulWidget {
  const _CancellationReasonDialog();

  @override
  State<_CancellationReasonDialog> createState() =>
      _CancellationReasonDialogState();
}

class _CancellationReasonDialogState extends State<_CancellationReasonDialog> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Cancel service booking'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Cancellation reason',
            border: OutlineInputBorder(),
          ),
          validator: (value) =>
              value == null || value.trim().isEmpty ? 'Enter a reason.' : null,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Keep booking'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.of(context).pop(_controller.text.trim());
            }
          },
          child: const Text('Cancel booking'),
        ),
      ],
    );
  }
}

String _recordName(Map<String, dynamic> record) {
  final name = (record['full_name'] as String?)?.trim();
  if (name != null && name.isNotEmpty) return name;
  final email = record['email'] as String? ?? '';
  return email.isEmpty ? 'Customer' : email.split('@').first;
}

String _vehicleLabel(Map<String, dynamic> vehicle) {
  final name = [
    vehicle['brand'] as String? ?? '',
    vehicle['model'] as String? ?? '',
  ].where((part) => part.isNotEmpty).join(' ');
  return name.isEmpty ? 'Vehicle' : name;
}

String _formatDate(Object? value) {
  final date = DateTime.tryParse(value?.toString() ?? '');
  return date == null ? '—' : DateFormat('d MMM yyyy').format(date);
}

String _statusLabel(String status) =>
    status.replaceAll('_', ' ').capitalizeWords;

String _actionLabel(String status) {
  return switch (status) {
    AppConstants.statusConfirmed => 'Approve request',
    AppConstants.statusVehicleReceived => 'Mark vehicle received',
    AppConstants.statusInProgress => 'Start service',
    AppConstants.statusCompleted => 'Mark completed',
    AppConstants.statusCancelled => 'Cancel booking',
    _ => _statusLabel(status),
  };
}
