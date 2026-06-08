import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/app/routes.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/data/services/location_service.dart';
import 'package:rydar/data/storage/onboarding_storage.dart';
import 'package:rydar/shared/widgets/background/rydar_ambient_background.dart';
import 'package:rydar/state/location_state.dart';
import 'package:rydar/state/ride_session.dart';
/// In-app rationale before the Android/iOS system location permission dialog.
class LocationPermissionScreen extends ConsumerStatefulWidget {
  const LocationPermissionScreen({super.key});

  @override
  ConsumerState<LocationPermissionScreen> createState() =>
      _LocationPermissionScreenState();
}

class _LocationPermissionScreenState
    extends ConsumerState<LocationPermissionScreen> {  final _locationService = LocationService();

  var _checking = true;
  var _requesting = false;
  AppLocationPermission? _status;

  @override
  void initState() {
    super.initState();
    _refreshStatus(autoContinueIfGranted: true);
  }

  Future<void> _refreshStatus({bool autoContinueIfGranted = false}) async {
    setState(() => _checking = true);

    final status = await _locationService.permissionStatus();
    if (!mounted) return;

    if (autoContinueIfGranted && status == AppLocationPermission.granted) {
      await _finishOnboarding();
      return;
    }

    setState(() {
      _checking = false;
      _status = status;
    });
  }

  Future<void> _finishOnboarding() async {
    await ref.read(rideSessionProvider.notifier).refreshCurrentLocationPickup(
          ref.read(locationServiceProvider),
        );
    await OnboardingStorage.markComplete();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, AppRoutes.home);
  }
  Future<void> _allow() async {
    if (_requesting) return;

    if (_status == AppLocationPermission.deniedForever ||
        _status == AppLocationPermission.serviceDisabled) {
      if (_status == AppLocationPermission.serviceDisabled) {
        await _locationService.openLocationSettings();
      } else {
        await _locationService.openAppSettings();
      }
      if (!mounted) return;
      await _refreshStatus();
      return;
    }

    setState(() => _requesting = true);

    final status = await _locationService.requestPermission();
    if (!mounted) return;

    setState(() {
      _requesting = false;
      _status = status;
    });

    if (status == AppLocationPermission.granted) {
      await _finishOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0C0A),
      body: RydarAmbientBackground(
        style: AmbientBackgroundStyle.splash,
        child: SafeArea(
          child: _checking
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primaryLime),
                )
              : Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: _requesting
                            ? null
                            : () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back),
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const Expanded(
                      child: Center(child: _LocationHeroCard()),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                      child: FilledButton(
                        onPressed: _requesting ? null : _allow,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(54),
                          backgroundColor: AppColors.primaryLime,
                          foregroundColor: AppColors.onPrimaryLime,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: _requesting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.onPrimaryLime,
                                ),
                              )
                            : Text(
                                'Allow',
                                style: AppTextStyles.textTheme.labelLarge
                                    ?.copyWith(
                                  color: AppColors.onPrimaryLime,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextButton(
                            onPressed: _requesting ? null : _finishOnboarding,
                            child: Text(
                              'Allow Later',
                              style: AppTextStyles.textTheme.labelLarge
                                  ?.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _LocationHeroCard extends StatelessWidget {
  const _LocationHeroCard();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 84,
          height: 84,
          decoration: BoxDecoration(
            color: AppColors.primaryLime.withValues(alpha: 0.14),
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.primaryLime.withValues(alpha: 0.32),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryLime.withValues(alpha: 0.12),
                blurRadius: 32,
              ),
            ],
          ),
          child: const Icon(
            Icons.location_on_rounded,
            size: 40,
            color: AppColors.primaryLime,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Allow Location Access',
          textAlign: TextAlign.center,
          style: AppTextStyles.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w900,
            fontSize: 24,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'For Current Location pickup only.',
          textAlign: TextAlign.center,
          style: AppTextStyles.textTheme.bodyMedium?.copyWith(
            color: AppColors.onSurfaceVariant,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}
