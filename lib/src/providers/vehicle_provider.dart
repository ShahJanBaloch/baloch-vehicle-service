import 'package:uuid/uuid.dart';
import 'package:meta/meta.dart';
// Vehicle Provider - Vehicle State Management

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:baloch_vehicle_service/src/models/vehicle_model.dart';
import 'package:baloch_vehicle_service/src/repositories/vehicle_repository.dart';
import 'package:baloch_vehicle_service/src/utils/result.dart';
import 'package:baloch_vehicle_service/src/utils/logger.dart';

// Vehicle State
@immutable
sealed class VehicleState {
  const VehicleState();
}

class VehicleInitial extends VehicleState {
  const VehicleInitial();
}

class VehicleLoading extends VehicleState {
  const VehicleLoading();
}

class VehicleLoaded extends VehicleState {
  const VehicleLoaded(this.vehicles);
  final List<Vehicle> vehicles;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VehicleLoaded &&
          runtimeType == other.runtimeType &&
          vehicles == other.vehicles;

  @override
  int get hashCode => vehicles.hashCode;
}

class VehicleError extends VehicleState {
  const VehicleError(this.message);
  final String message;
}

class VehicleOperationLoading extends VehicleState {
  const VehicleOperationLoading(this.previousState, this.operation);
  final VehicleState previousState;
  final String operation;
}

// Vehicle Notifier
class VehicleNotifier extends StateNotifier<VehicleState> {
  VehicleNotifier(this._vehicleRepository) : super(const VehicleInitial());
  final VehicleRepository _vehicleRepository;

  // Load user's vehicles
  Future<void> loadVehicles(String userId) async {
    state = const VehicleLoading();
    var result = await _vehicleRepository.getUserVehicles(userId);
    result.when(
      success: (vehicles) => state = VehicleLoaded(vehicles),
      failure: (exception) => state = VehicleError(exception.message),
    );
  }

  // Add vehicle
  Future<Result<Vehicle>> addVehicle(
      VehicleFormData formData, String userId) async {
    var previousState = state;
    state = VehicleOperationLoading(previousState, 'add');

    try {
      AppLogger.ui('Vehicle', 'Adding new vehicle');

      var vehicle = Vehicle(
        id: const Uuid().v4(),
        userId: userId,
        vehicleType: formData.vehicleType!,
        brand: formData.brand!,
        model: formData.model!,
        manufacturingYear: formData.manufacturingYear!,
        registrationNumber:
            formData.registrationNumber!.toUpperCase().replaceAll(' ', ''),
        fuelType: formData.fuelType!,
        currentMileage: formData.currentMileage!,
        imageUrl: formData.imageUrl,
        vin: formData.vin,
        color: formData.color,
        engineSize: formData.engineSize,
        transmissionType: formData.transmissionType,
        notes: formData.notes,
        createdAt: DateTime.now(),
      );

      var result = await _vehicleRepository.insert(vehicle);
      final newVehicle = result.dataOrNull;
      if (newVehicle == null) {
        final exception = result.exceptionOrNull;
        if (exception != null) {
          state = VehicleError(exception.message);
        }
        return result;
      }

      var savedVehicle = newVehicle;
      if (formData.imageBytes != null) {
        final uploadResult = await _vehicleRepository.uploadVehicleImageBytes(
          newVehicle.id,
          formData.imageBytes!,
        );
        final uploadUrl = uploadResult.dataOrNull;
        if (uploadUrl != null) {
          final updateResult = await _vehicleRepository.update(
            newVehicle.id,
            newVehicle.copyWith(imageUrl: uploadUrl),
          );
          final updatedVehicle = updateResult.dataOrNull;
          if (updatedVehicle != null) {
            savedVehicle = updatedVehicle;
          }
        }
      }

      if (previousState is VehicleLoaded) {
        state = VehicleLoaded([savedVehicle, ...previousState.vehicles]);
      } else {
        state = VehicleLoaded([savedVehicle]);
      }
      return Result.success(savedVehicle);
    } catch (e, stackTrace) {
      AppLogger.apiError('ADD_VEHICLE', 'vehicle', e, stackTrace: stackTrace);
      var exception = toAppException(e, stackTrace);
      state = VehicleError(exception.message);
      return Result.failure(exception);
    }
  }

  // Update vehicle
  Future<Result<Vehicle>> updateVehicle(
      String vehicleId, VehicleFormData formData) async {
    var previousState = state;
    state = VehicleOperationLoading(previousState, 'update');

    try {
      AppLogger.ui('Vehicle', 'Updating vehicle $vehicleId');

      var result = await _vehicleRepository.update(
        vehicleId,
        Vehicle(
          id: vehicleId,
          userId: '', // Will be ignored in update
          vehicleType: formData.vehicleType ?? '',
          brand: formData.brand ?? '',
          model: formData.model ?? '',
          manufacturingYear: formData.manufacturingYear ?? 0,
          registrationNumber: (formData.registrationNumber ?? '')
              .toUpperCase()
              .replaceAll(RegExp(r'\s+'), ''),
          fuelType: formData.fuelType ?? '',
          currentMileage: formData.currentMileage ?? 0,
          imageUrl: formData.imageUrl,
          vin: formData.vin,
          color: formData.color,
          engineSize: formData.engineSize,
          transmissionType: formData.transmissionType,
          notes: formData.notes,
          createdAt: DateTime.now(),
        ),
      );

      result.when(
        success: (updatedVehicle) {
          if (previousState is VehicleLoaded) {
            var updatedList = previousState.vehicles.map((v) {
              return v.id == vehicleId ? updatedVehicle : v;
            }).toList();
            state = VehicleLoaded(updatedList);
          }
        },
        failure: (exception) => state = VehicleError(exception.message),
      );
      return result;
    } catch (e, stackTrace) {
      AppLogger.apiError('UPDATE_VEHICLE', 'vehicle', e,
          stackTrace: stackTrace);
      var exception = toAppException(e, stackTrace);
      state = VehicleError(exception.message);
      return Result.failure(exception);
    }
  }

  // Delete vehicle
  Future<Result<void>> deleteVehicle(String vehicleId) async {
    var previousState = state;
    state = VehicleOperationLoading(previousState, 'delete');

    try {
      AppLogger.ui('Vehicle', 'Deleting vehicle $vehicleId');

      var result = await _vehicleRepository.delete(vehicleId);
      result.when(
        success: (_) {
          if (previousState is VehicleLoaded) {
            var updatedList =
                previousState.vehicles.where((v) => v.id != vehicleId).toList();
            state = VehicleLoaded(updatedList);
          }
        },
        failure: (exception) => state = VehicleError(exception.message),
      );
      return result;
    } catch (e, stackTrace) {
      AppLogger.apiError('DELETE_VEHICLE', 'vehicle', e,
          stackTrace: stackTrace);
      var exception = toAppException(e, stackTrace);
      state = VehicleError(exception.message);
      return Result.failure(exception);
    }
  }

  // Upload vehicle image
  Future<Result<String>> uploadImage(String vehicleId, String filePath) async {
    try {
      AppLogger.ui('Vehicle', 'Uploading image for $vehicleId');
      return await _vehicleRepository.uploadVehicleImage(vehicleId, filePath);
    } catch (e, stackTrace) {
      AppLogger.apiError('UPLOAD_VEHICLE_IMAGE', 'vehicle', e,
          stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  // Get vehicle by ID
  Future<Result<Vehicle?>> getVehicle(String vehicleId) async {
    try {
      return await _vehicleRepository.getById(vehicleId);
    } catch (e, stackTrace) {
      AppLogger.apiError('GET_VEHICLE', 'vehicle', e, stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  // Refresh vehicles
  Future<void> refresh(String userId) async {
    await loadVehicles(userId);
  }
}

// Providers
final vehicleStateProvider =
    StateNotifierProvider<VehicleNotifier, VehicleState>((ref) {
  var vehicleRepository = ref.watch(vehicleRepositoryProvider);
  return VehicleNotifier(vehicleRepository);
});

final userVehiclesProvider = Provider<List<Vehicle>>((ref) {
  var vehicleState = ref.watch(vehicleStateProvider);
  return vehicleState is VehicleLoaded ? vehicleState.vehicles : [];
});

final vehicleLoadingProvider = Provider<bool>((ref) {
  var vehicleState = ref.watch(vehicleStateProvider);
  return vehicleState is VehicleLoading ||
      vehicleState is VehicleOperationLoading;
});
