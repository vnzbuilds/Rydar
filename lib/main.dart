import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/app/app.dart';
import 'package:rydar/app/routes.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/data/fare/services/fare_engine.dart';
import 'package:rydar/data/services/supabase_bootstrap.dart';
import 'package:rydar/data/storage/onboarding_storage.dart';
import 'package:rydar/data/storage/ride_activity_storage.dart';
import 'package:rydar/data/storage/saved_places_storage.dart';
import 'package:rydar/shared/widgets/account_cloud_sync.dart';
import 'package:rydar/state/profile_state.dart';
import 'package:rydar/state/ride_session.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    final savedPlacesStorage = await SavedPlacesStorage.create();
    final rideActivityStorage = await RideActivityStorage.create();
    final onboardingComplete = await OnboardingStorage.isComplete();
    final fareEngine = await FareEngine.loadFromAssets();
    await SupabaseBootstrap.initialize();

    runApp(
      ProviderScope(
        overrides: [
          savedPlacesStorageProvider.overrideWithValue(savedPlacesStorage),
          rideActivityStorageProvider.overrideWithValue(rideActivityStorage),
          fareEngineProvider.overrideWithValue(fareEngine),
        ],
        child: AccountCloudSync(
          child: RydarApp(
            initialRoute: onboardingComplete ? AppRoutes.home : AppRoutes.splash,
          ),
        ),
      ),
    );
  } catch (error, stackTrace) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'RYDAR bootstrap',
      ),
    );
    runApp(BootstrapErrorApp(error: error));
  }
}

class BootstrapErrorApp extends StatelessWidget {
  const BootstrapErrorApp({super.key, required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: AppColors.primaryLime,
                    size: 42,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'RYDAR failed to start',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.onSurface,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    error.toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.onSurfaceVariant,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
