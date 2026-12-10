import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:baloch_vehicle_service/src/widgets/widgets.dart';
import 'package:baloch_vehicle_service/src/providers/providers.dart';
import 'package:baloch_vehicle_service/src/utils/date_time_utils.dart';
import 'package:baloch_vehicle_service/src/models/booking_model.dart';

class BookServiceScreen extends ConsumerStatefulWidget {
  const BookServiceScreen({super.key});

  @override
  ConsumerState<BookServiceScreen> createState() => _BookServiceScreenState();
}

class _BookServiceScreenState extends ConsumerState<BookServiceScreen> {
  String? _selectedVehicleId;
  String? _selectedCategoryId;
  final _descController = TextEditingController();
  DateTime? _selectedDate;
  String? _selectedTime;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      var user = ref.read(currentUserProvider);
      if (user != null) {
        ref.read(vehicleStateProvider.notifier).loadVehicles(user.id);
      }
      ref.read(serviceCategoryStateProvider.notifier).loadCategories();
    });
  }

  @override
  void dispose() {
    _descController.dispose();
    super.dispose();
  }

  List<String> get _timeSlots {
    var now = DateTime.now();
    var base = _selectedDate ?? now;
    return DateTimeUtils.generateTimeSlots(
            date: base, startHour: 9, endHour: 18, intervalMinutes: 30)
        .map((d) =>
            '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}')
        .toList();
  }

  Future<void> _submit() async {
    if (_selectedVehicleId == null ||
        _selectedCategoryId == null ||
        _selectedDate == null ||
        _selectedTime == null) {
      setState(() => _errorMessage = 'Please fill all required fields');
      return;
    }
    setState((){
      _isLoading = true;
      _errorMessage = null;
    });

    var user = ref.read(currentUserProvider);
    if (user == null) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Not authenticated';
      });
      return;
    }

    var formData = BookingFormData(
      vehicleId: _selectedVehicleId,
      serviceCategoryId: _selectedCategoryId,
      serviceDescription: _descController.text.trim().isEmpty
          ? null
          : _descController.text.trim(),
      preferredDate: _selectedDate,
      preferredTime: _selectedTime,
    );

    var result = await ref
        .read(bookingStateProvider.notifier)
        .createBooking(formData, user.id);
    if (!mounted) return;
    result.when(
      success: (booking) => context.go('/booking/confirmation/${booking.id}'),
      failure: (e) => setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      }),
    );
  }

  // UI of booking screen
  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var vehicles = ref.watch(userVehiclesProvider);
    var categories = ref.watch(serviceCategoriesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Book Service')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Vehicle selection
              Text('Select Vehicle',
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              ...vehicles.map(
                (v) => CompactVehicleCard(
                  vehicle: v,
                  isSelected: _selectedVehicleId == v.id,
                  onTap: () => setState(() => _selectedVehicleId = v.id),
                ),
              ),
              if (vehicles.isEmpty)
                const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No vehicles. Add one first.')),
              const SizedBox(height: 16),
              // Service category
              Text('Service Category',
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: categories
                    .map(
                      (c) => ServiceCategoryCard(
                        category: c,
                        isSelected: _selectedCategoryId == c.id,
                        onTap: () => setState(() => _selectedCategoryId = c.id),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 16),
              // Description
              CustomTextField(
                  label: 'Service Description (optional)',
                  controller: _descController,
                  maxLines: 3),
              const SizedBox(height: 16),
              // Date
              DatePickerField(
                label: 'Preferred Date',
                value: _selectedDate,
                onChanged: (d) => setState(() => _selectedDate = d),
                firstDate: DateTime.now(),
              ),
              const SizedBox(height: 16),
              // Time slots
              Text('Preferred Time',
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _timeSlots
                    .map(
                      (t) => ChoiceChip(
                        label: Text(t),
                        selected: _selectedTime == t,
                        onSelected: (s) =>
                            setState(() => _selectedTime = s ? t : null),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 24),
              if (_errorMessage != null) ...[
                Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: theme.colorScheme.errorContainer
                            .withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(8)),
                    child: Text(_errorMessage!,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: theme.colorScheme.error))),
                const SizedBox(height: 16),
              ],
              PrimaryButton(
                  label: 'Submit Booking',
                  isLoading: _isLoading,
                  onPressed: _isLoading ? null : _submit),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
