import 'package:flutter_test/flutter_test.dart';

import 'package:baloch_vehicle_service/src/constants/app_constants.dart';
import 'package:baloch_vehicle_service/src/screens/admin/admin_booking_status.dart';

void main() {
  group('nextAdminBookingStatuses', () {
    test('offers approval and cancellation for a new request', () {
      expect(
        nextAdminBookingStatuses(AppConstants.statusRequested),
        [
          AppConstants.statusConfirmed,
          AppConstants.statusCancelled,
        ],
      );
    });

    test('advances service through the workshop workflow', () {
      expect(
        nextAdminBookingStatuses(AppConstants.statusConfirmed),
        [
          AppConstants.statusVehicleReceived,
          AppConstants.statusCancelled,
        ],
      );
      expect(
        nextAdminBookingStatuses(AppConstants.statusVehicleReceived),
        [
          AppConstants.statusInProgress,
          AppConstants.statusCancelled,
        ],
      );
      expect(
        nextAdminBookingStatuses(AppConstants.statusInProgress),
        [
          AppConstants.statusCompleted,
          AppConstants.statusCancelled,
        ],
      );
    });

    test('does not allow moving completed or cancelled bookings', () {
      expect(nextAdminBookingStatuses(AppConstants.statusCompleted), isEmpty);
      expect(nextAdminBookingStatuses(AppConstants.statusCancelled), isEmpty);
      expect(nextAdminBookingStatuses('unknown'), isEmpty);
    });
  });
}
