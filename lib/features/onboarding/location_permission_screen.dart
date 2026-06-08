import 'package:flutter/material.dart';
import 'package:rydar/app/routes.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/data/services/location_service.dart';
import 'package:rydar/data/storage/onboarding_storage.dart';
import 'package:rydar/shared/widgets/motion/staggered_entrance.dart';

/// In-app rationale before the Android/iOS system location permission dialog.
class LocationPermissionScreen extends StatefulWidget {
  const LocationPermissionScreen({super.key});

  @override
  State<LocationPermissionScreen> createState() =>
      _LocationPermissionScreenState();
}

class _LocationPermissionScreenState extends State<LocationPermissionScreen> {
  final _locationService = LocationService();

  var _checking = true;
  var _requesting = false;
  AppLocationPermission? _status;
  String? _message;

  @override
  void initState() {
    super.initState();
    _refreshStatus(autoContinueIfGranted: true);
  }

  Future<void> _refreshStatus({bool autoContinueIfGranted = false}) async {
    setState(() {
      _checking = true;
      _message = null;
    });

    final status = await _locationService.permissionStatus();
    if (!mounted) return;

    if (autoContinueIfGranted && status == AppLocationPermission.granted) {
      await _finishOnboarding();
      return;
    }

    setState(() {
      _checking = false;
      _status = status;
      _message = _statusMessage(status);
    });
  }

  String? _statusMessage(AppLocationPermission status) {
    return switch (status) {
      AppLocationPermission.serviceDisabled =>
        'Location services are turned off on this device. Enable GPS to use your current pickup.',
      AppLocationPermission.deniedForever =>
        'Location access was permanently denied. Open Settings to allow RYDAR to use your location, or continue and pick pickup manually.',
      AppLocationPermission.denied =>
        'Location access is needed for pickup suggestions and Metro Manila route checks.',
      AppLocationPermission.granted => null,
    };
  }

  Future<void> _finishOnboarding() async {
    await OnboardingStorage.markComplete();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, AppRoutes.home);
  }

  Future<void> _requestPermission() async {
    if (_requesting) return;
    setState(() => _requesting = true);

    final status = await _locationService.requestPermission();
    if (!mounted) return;

    setState(() {
      _requesting = false;
      _status = status;
      _message = _statusMessage(status);
    });

    if (status == AppLocationPermission.granted) {
      await _finishOnboarding();
    }
  }

  Future<void> _openSettings() async {
    if (_status == AppLocationPermission.serviceDisabled) {
      await _locationService.openLocationSettings();
    } else {
      await _locationService.openAppSettings();
    }
    if (!mounted) return;
    await _refreshStatus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: _checking
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primaryLime),
              )
            : LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - 32,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: StaggeredEntrance(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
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
                              const SizedBox(height: 8),
                              const _LocationHeroCard(),
                              if (_message != null) ...[
                                const SizedBox(height: 12),
                                _StatusBanner(
                                  status:
                                      _status ?? AppLocationPermission.denied,
                                  message: _message!,
                                ),
                              ],
                              const SizedBox(height: 16),
                              _PermissionReasonCard(
                                icon: Icons.my_location,
                                title: 'Faster pickup setup',
                                subtitle:
                                    'Use your GPS location only when you choose Current Location.',
                              ),
                              const SizedBox(height: 10),
                              _PermissionReasonCard(
                                icon: Icons.map_outlined,
                                title: 'NCR availability check',
                                subtitle:
                                    'We check if pickup is inside Metro Manila before showing rides.',
                              ),
                              const SizedBox(height: 10),
                              _PermissionReasonCard(
                                icon: Icons.shield_outlined,
                                title: 'Privacy first',
                                subtitle:
                                    'RYDAR does not track you after you leave for the provider app.',
                              ),
                              const SizedBox(height: 20),
                              _primaryAction(),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: _requesting
                                    ? null
                                    : _finishOnboarding,
                                child: Text(
                                  'Not now — pick location manually',
                                  style: AppTextStyles.textTheme.labelLarge
                                      ?.copyWith(
                                        color: AppColors.onSurfaceVariant,
                                      ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'You can change this anytime in your phone settings.',
                                textAlign: TextAlign.center,
                                style: AppTextStyles.textTheme.labelSmall
                                    ?.copyWith(
                                      color: AppColors.onSurfaceVariant
                                          .withValues(alpha: 0.75),
                                      height: 1.5,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  Widget _primaryAction() {
    if (_status == AppLocationPermission.deniedForever ||
        _status == AppLocationPermission.serviceDisabled) {
      return FilledButton.icon(
        onPressed: _requesting ? null : _openSettings,
        icon: const Icon(Icons.settings_outlined, size: 18),
        label: Text(
          _status == AppLocationPermission.serviceDisabled
              ? 'Open location settings'
              : 'Open app settings',
        ),
        style: _primaryButtonStyle(),
      );
    }

    return FilledButton.icon(
      onPressed: _requesting ? null : _requestPermission,
      icon: _requesting
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.onPrimaryLime,
              ),
            )
          : const Icon(Icons.near_me_rounded, size: 18),
      label: Text(
        _status == AppLocationPermission.denied
            ? 'Try again'
            : 'Allow location access',
      ),
      style: _primaryButtonStyle(),
    );
  }

  ButtonStyle _primaryButtonStyle() {
    return FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(54),
      backgroundColor: AppColors.primaryLime,
      foregroundColor: AppColors.onPrimaryLime,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }
}

class _LocationHeroCard extends StatelessWidget {
  const _LocationHeroCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      decoration: BoxDecoration(
        color: AppColors.warmCard,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: AppColors.primaryLime.withValues(alpha: 0.12),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryLime.withValues(alpha: 0.08),
            blurRadius: 42,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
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
            ),
            child: const Icon(
              Icons.location_on_rounded,
              size: 40,
              color: AppColors.primaryLime,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Allow location access',
            textAlign: TextAlign.center,
            style: AppTextStyles.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w900,
              fontSize: 25,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Use your current pickup and check Metro Manila ride availability faster.',
            textAlign: TextAlign.center,
            style: AppTextStyles.textTheme.bodyMedium?.copyWith(
              color: AppColors.onSurfaceVariant,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}

class _PermissionReasonCard extends StatelessWidget {
  const _PermissionReasonCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warmCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color.fromRGBO(255, 220, 120, 0.07)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primaryLime.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: AppColors.primaryLime),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTextStyles.textTheme.bodySmall?.copyWith(
                    color: AppColors.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.status, required this.message});

  final AppLocationPermission status;
  final String message;

  @override
  Widget build(BuildContext context) {
    final warning = status != AppLocationPermission.granted;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: warning
            ? const Color(0x26FB923C)
            : AppColors.primaryLime.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: warning
              ? const Color(0x40FB923C)
              : AppColors.primaryLime.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            warning ? Icons.info_outline : Icons.check_circle_outline,
            size: 18,
            color: warning ? const Color(0xFFFB923C) : AppColors.primaryLime,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.textTheme.bodySmall?.copyWith(
                height: 1.5,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
