import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:baloch_vehicle_service/src/widgets/widgets.dart';
import 'package:baloch_vehicle_service/src/providers/providers.dart';
import 'package:baloch_vehicle_service/src/models/vehicle_model.dart';

class MyVehiclesScreen extends ConsumerStatefulWidget {
  const MyVehiclesScreen({super.key});

  @override
  ConsumerState<MyVehiclesScreen> createState() => _MyVehiclesScreenState();
}

class _MyVehiclesScreenState extends ConsumerState<MyVehiclesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      var user = ref.read(currentUserProvider);
      if (user != null) {
        ref.read(vehicleStateProvider.notifier).loadVehicles(user.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    var vehicles = ref.watch(userVehiclesProvider);
    var isLoading = ref.watch(vehicleLoadingProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Vehicles')),
      body: isLoading && vehicles.isEmpty
          ? const Center(child: AppLoadingIndicator())
          : vehicles.isEmpty
              ? EmptyState(
                  icon: Icons.directions_car,
                  title: 'No Vehicles Yet',
                  message:
                      'Add your first vehicle to get started with service bookings.',
                  actionLabel: 'Add Vehicle',
                  actionIcon: Icons.add,
                  onAction: () => context.go('/vehicles/add'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 80),
                  itemCount: vehicles.length,
                  itemBuilder: (context, index) {
                    var vehicle = vehicles[index];
                    return VehicleCard(
                      vehicle: vehicle,
                      onTap: () => context.go('/vehicles/${vehicle.id}'),
                      onEdit: () => context.go('/vehicles/${vehicle.id}/edit'),
                      onDelete: () => _confirmDelete(context, vehicle),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/vehicles/add'),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Vehicle vehicle) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Vehicle'),
        content:
            Text('Are you sure you want to delete ${vehicle.displayName}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final messenger = ScaffoldMessenger.maybeOf(ctx);
              var result = await ref
                  .read(vehicleStateProvider.notifier)
                  .deleteVehicle(vehicle.id);
              if (!mounted) return;
              messenger?.showSnackBar(SnackBar(
                  content: Text(result.isSuccess
                      ? 'Vehicle deleted'
                      : 'Failed to delete')));
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
