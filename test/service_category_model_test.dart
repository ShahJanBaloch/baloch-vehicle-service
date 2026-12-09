import 'package:flutter_test/flutter_test.dart';

import 'package:baloch_vehicle_service/src/models/booking_model.dart';

void main() {
  test('ServiceCategory parses Supabase snake_case columns', () {
    final category = ServiceCategory.fromJson({
      'id': 'category-1',
      'category_name': 'Oil Change',
      'description': 'Engine oil and filter replacement',
      'icon_name': 'oil',
      'display_order': 1,
      'is_active': true,
    });

    expect(category.categoryName, 'Oil Change');
    expect(category.description, 'Engine oil and filter replacement');
    expect(category.iconName, 'oil');
    expect(category.displayOrder, 1);
    expect(category.isActive, isTrue);
  });
}
