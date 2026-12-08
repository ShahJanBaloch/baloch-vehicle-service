import 'package:flutter/material.dart';

import 'package:baloch_vehicle_service/src/widgets/dashboard/dashboard_layout.dart';

const adminNavigationItems = [
  DashboardNavItem(
    label: 'Dashboard overview',
    path: '/admin/dashboard',
    icon: Icons.grid_view_rounded,
  ),
  DashboardNavItem(
    label: 'Customers',
    path: '/admin/users',
    icon: Icons.people_outline_rounded,
  ),
  DashboardNavItem(
    label: 'Vehicles',
    path: '/admin/vehicles',
    icon: Icons.directions_car_outlined,
  ),
  DashboardNavItem(
    label: 'Service bookings',
    path: '/admin/bookings',
    icon: Icons.receipt_long_outlined,
  ),
];
