// Vehicle Model

import 'package:freezed_annotation/freezed_annotation.dart';

part 'vehicle_model.freezed.dart';
part 'vehicle_model.g.dart';

@freezed
class Vehicle with _$Vehicle {
  const factory Vehicle({
    required String id,
    required String userId,
    required String vehicleType,
    required String brand,
    required String model,
    required int manufacturingYear,
    required String registrationNumber,
    required String fuelType,
    required int currentMileage,
    required DateTime createdAt,
    String? imageUrl,
    String? vin,
    String? color,
    String? engineSize,
    String? transmissionType,
    String? notes,
    DateTime? updatedAt,
  }) = _Vehicle;

  factory Vehicle.fromJson(Map<String, dynamic> json) =>
      _$VehicleFromJson(json);
}

@freezed
class VehicleFormData with _$VehicleFormData {
  const factory VehicleFormData({
    String? vehicleType,
    String? brand,
    String? model,
    int? manufacturingYear,
    String? registrationNumber,
    String? fuelType,
    int? currentMileage,
    String? imageUrl,
    String? vin,
    String? color,
    String? engineSize,
    String? transmissionType,
    String? notes,
  }) = _VehicleFormData;

  factory VehicleFormData.fromJson(Map<String, dynamic> json) =>
      _$VehicleFormDataFromJson(json);
}

// Extensions
extension VehicleExtension on Vehicle {
  String get displayName => '$brand $model ($manufacturingYear)';
  String get shortDisplay => '$brand $model';
  String get registrationDisplay => registrationNumber
      .toUpperCase()
      .replaceAllMapped(
        RegExp('.{3}'),
        (match) => '${match[0]} ',
      )
      .trim();

  bool get hasImage => imageUrl != null && imageUrl!.isNotEmpty;

  String get age {
    var currentYear = DateTime.now().year;
    return '$currentYear - $manufacturingYear = ${currentYear - manufacturingYear} years';
  }
}

extension VehicleFormDataExtension on VehicleFormData {
  bool get isValid {
    return vehicleType != null &&
        brand != null &&
        model != null &&
        manufacturingYear != null &&
        registrationNumber != null &&
        fuelType != null &&
        currentMileage != null;
  }

  Map<String, dynamic> toJsonForInsert(String userId) {
    return {
      'user_id': userId,
      'vehicle_type': vehicleType,
      'brand': brand,
      'model': model,
      'manufacturing_year': manufacturingYear,
      'registration_number':
          registrationNumber!.toUpperCase().replaceAll(' ', ''),
      'fuel_type': fuelType,
      'current_mileage': currentMileage,
      'image_url': imageUrl,
      'vin': vin,
      'color': color,
      'engine_size': engineSize,
      'transmission_type': transmissionType,
      'notes': notes,
    };
  }

  Map<String, dynamic> toJsonForUpdate() {
    return {
      if (vehicleType != null) 'vehicle_type': vehicleType,
      if (brand != null) 'brand': brand,
      if (model != null) 'model': model,
      if (manufacturingYear != null) 'manufacturing_year': manufacturingYear,
      if (registrationNumber != null)
        'registration_number':
            registrationNumber!.toUpperCase().replaceAll(' ', ''),
      if (fuelType != null) 'fuel_type': fuelType,
      if (currentMileage != null) 'current_mileage': currentMileage,
      if (imageUrl != null) 'image_url': imageUrl,
      if (vin != null) 'vin': vin,
      if (color != null) 'color': color,
      if (engineSize != null) 'engine_size': engineSize,
      if (transmissionType != null) 'transmission_type': transmissionType,
      if (notes != null) 'notes': notes,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }
}
