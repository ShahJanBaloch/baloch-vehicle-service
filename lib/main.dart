// Main App Entry Point

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:baloch_vehicle_service/src/config/env.dart';
import 'package:baloch_vehicle_service/src/config/router.dart';
import 'package:baloch_vehicle_service/src/config/supabase.dart';
import 'package:baloch_vehicle_service/src/config/theme.dart';
import 'package:baloch_vehicle_service/src/providers/providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Supabase
  await SupabaseConfig.initialize();
  
  runApp(const ProviderScope(child: BalochVehicleServiceApp()));
}

class BalochVehicleServiceApp extends ConsumerWidget {
  const BalochVehicleServiceApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var router = ref.watch(routerProvider);
    var theme = AppTheme.lightTheme;

    return MaterialApp.router(
      title: EnvConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: theme,
      routerConfig: router,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.0),
          ),
          child: child!,
        );
      },
    );
  }
}


