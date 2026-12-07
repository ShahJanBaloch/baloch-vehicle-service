import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:baloch_vehicle_service/src/widgets/widgets.dart';
import 'package:baloch_vehicle_service/src/providers/providers.dart';
import 'package:baloch_vehicle_service/src/models/vehicle_model.dart';

class VehicleDetailsScreen extends ConsumerStatefulWidget {
  const VehicleDetailsScreen({super.key, required this.vehicleId});
  final String vehicleId;

  @override
  ConsumerState<VehicleDetailsScreen> createState() =>
      _VehicleDetailsScreenState();
}

class _VehicleDetailsScreenState extends ConsumerState<VehicleDetailsScreen> {
  Vehicle? _vehicle;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    var result = await ref
        .read(vehicleStateProvider.notifier)
        .getVehicle(widget.vehicleId);
    if (mounted) {
      setState(() {
        _vehicle = result.dataOrNull;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    if (_isLoading) {
      return const Scaffold(body: Center(child: AppLoadingIndicator()));
    }
    if (_vehicle == null) {
      return Scaffold(
          appBar: AppBar(title: const Text('Vehicle')),
          body: const Center(child: Text('Vehicle not found')));
    }

    var v = _vehicle!;
    return Scaffold(
      appBar: AppBar(
        title: Text(v.displayName),
        actions: [
          IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => context.go('/vehicles/${v.id}/edit')),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: v.hasImage
                  ? Image.network(v.imageUrl!,
                      height: 200, width: double.infinity, fit: BoxFit.cover)
                  : Container(
                      height: 200,
                      color: theme.colorScheme.surfaceContainerLow,
                      child: Center(
                          child: Icon(Icons.directions_car,
                              size: 64,
                              color: theme.colorScheme.onSurfaceVariant))),
            ),
            const SizedBox(height: 20),
            // Info grid
            _InfoRow(label: 'Type', value: v.vehicleType),
            _InfoRow(label: 'Brand', value: v.brand),
            _InfoRow(label: 'Model', value: v.model),
            _InfoRow(label: 'Year', value: v.manufacturingYear.toString()),
            _InfoRow(label: 'Registration', value: v.registrationNumber),
            _InfoRow(label: 'Fuel Type', value: v.fuelType),
            _InfoRow(label: 'Mileage', value: '${v.currentMileage} km'),
            if (v.color != null) _InfoRow(label: 'Color', value: v.color!),
            if (v.vin != null) _InfoRow(label: 'VIN', value: v.vin!),
            if (v.engineSize != null)
              _InfoRow(label: 'Engine Size', value: v.engineSize!),
            if (v.transmissionType != null)
              _InfoRow(label: 'Transmission', value: v.transmissionType!),
            if (v.notes != null) ...[
              const SizedBox(height: 12),
              Text('Notes',
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(v.notes!, style: theme.textTheme.bodyMedium),
            ],
            const SizedBox(height: 24),
            PrimaryButton(
                label: 'Book Service',
                onPressed: () => context.go('/book-service')),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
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
