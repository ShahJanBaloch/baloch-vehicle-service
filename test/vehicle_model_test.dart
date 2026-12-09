import 'package:flutter_test/flutter_test.dart';

import 'package:baloch_vehicle_service/src/models/vehicle_model.dart';

void main() {
  test('Vehicle parses Supabase snake_case columns', () {
    final vehicle = Vehicle.fromJson({
      'id': 'vehicle-1',
      'user_id': 'user-1',
      'vehicle_type': 'Car',
      'brand': 'Toyota',
      'model': 'Corolla',
      'manufacturing_year': 2024,
      'registration_number': 'ABC123',
      'fuel_type': 'Petrol',
      'current_mileage': 34767,
      'image_url': null,
      'vin': null,
      'color': 'Blue',
      'engine_size': null,
      'transmission_type': null,
      'notes': null,
      'created_at': '2026-12-09T08:00:00.000Z',
      'updated_at': null,
    });

    expect(vehicle.userId, 'user-1');
    expect(vehicle.vehicleType, 'Car');
    expect(vehicle.manufacturingYear, 2024);
    expect(vehicle.registrationNumber, 'ABC123');
    expect(vehicle.fuelType, 'Petrol');
    expect(vehicle.currentMileage, 34767);
    expect(vehicle.createdAt, DateTime.parse('2026-12-09T08:00:00.000Z'));
  });
}
