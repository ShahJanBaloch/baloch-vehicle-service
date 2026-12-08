import 'package:baloch_vehicle_service/src/constants/app_constants.dart';

List<String> nextAdminBookingStatuses(String currentStatus) {
  return switch (currentStatus) {
    AppConstants.statusRequested => [
        AppConstants.statusConfirmed,
        AppConstants.statusCancelled,
      ],
    AppConstants.statusConfirmed => [
        AppConstants.statusVehicleReceived,
        AppConstants.statusCancelled,
      ],
    AppConstants.statusVehicleReceived => [
        AppConstants.statusInProgress,
        AppConstants.statusCancelled,
      ],
    AppConstants.statusInProgress => [
        AppConstants.statusCompleted,
        AppConstants.statusCancelled,
      ],
    _ => const [],
  };
}
