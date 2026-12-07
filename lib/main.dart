// Main App Entry Point
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:baloch_vehicle_service/src/config/env.dart';
import 'package:baloch_vehicle_service/src/config/router.dart';
import 'package:baloch_vehicle_service/src/config/supabase.dart';
import 'package:baloch_vehicle_service/src/config/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');   // using flutter_dotenv to load environment variables from .env file

  if (EnvConfig.isSupabaseConfigured) {
    await SupabaseConfig.initialize();
  } else {
    runApp(const MaterialApp(home: SupabaseConfigurationScreen()));
    return;
  }

  runApp(const ProviderScope(child: BalochVehicleServiceApp()));
}

class SupabaseConfigurationScreen extends StatelessWidget {
  const SupabaseConfigurationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off_outlined, size: 64),
              SizedBox(height: 16),
              Text(
                'Supabase configuration required',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8),
              Text(
                'Start or build the app with SUPABASE_URL and ' //main text
                'SUPABASE_ANON_KEY supplied as --dart-define values.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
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
