import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class ProviderAppLauncher {
  const ProviderAppLauncher();

  static const _platform = MethodChannel('rydar/provider_launcher');

  Future<bool> openProvider(String providerCode) async {
    final target = _ProviderAppTarget.byCode(providerCode);
    if (target == null) return false;

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      for (final packageName in target.androidPackages) {
        if (await _isAndroidPackageInstalled(packageName)) {
          final launched = await _tryLaunchAndroidPackage(packageName);
          if (launched) return true;
        }
      }

      for (final packageName in target.androidPackages) {
        final storeLaunched = await _tryLaunch(
          Uri.parse('market://details?id=$packageName'),
        );
        if (storeLaunched) return true;

        final webStoreLaunched = await _tryLaunch(
          Uri.https('play.google.com', '/store/apps/details', {
            'id': packageName,
          }),
        );
        if (webStoreLaunched) return true;
      }
    }

    final urls = switch (defaultTargetPlatform) {
      TargetPlatform.android => target.androidFallbackUrls,
      TargetPlatform.iOS => target.iosUrls,
      _ => target.webUrls,
    };

    for (final url in urls) {
      final launched = await _tryLaunch(url);
      if (launched) return true;
    }
    return false;
  }

  Future<bool> _isAndroidPackageInstalled(String packageName) async {
    try {
      final result = await _platform.invokeMethod<bool>('isPackageInstalled', {
        'packageName': packageName,
      });
      return result ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _tryLaunchAndroidPackage(String packageName) async {
    try {
      final result = await _platform.invokeMethod<bool>('launchPackage', {
        'packageName': packageName,
      });
      return result ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _tryLaunch(Uri uri) async {
    try {
      if (!await canLaunchUrl(uri)) return false;
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}

class _ProviderAppTarget {
  const _ProviderAppTarget({
    required this.code,
    required this.androidPackages,
    required this.urlSchemes,
    required this.searchName,
  });

  final String code;
  final List<String> androidPackages;
  final List<String> urlSchemes;
  final String searchName;

  List<Uri> get androidFallbackUrls => [
    for (final scheme in urlSchemes) Uri.parse('$scheme://'),
    Uri.parse('market://search?q=${Uri.encodeComponent(searchName)}'),
    Uri.https('play.google.com', '/store/search', {
      'q': searchName,
      'c': 'apps',
    }),
  ];

  List<Uri> get iosUrls => [
    for (final scheme in urlSchemes) Uri.parse('$scheme://'),
    Uri.https('apps.apple.com', '/ph/search', {'term': searchName}),
  ];

  List<Uri> get webUrls => [
    Uri.https('www.google.com', '/search', {'q': '$searchName app'}),
  ];

  static const _targets = [
    _ProviderAppTarget(
      code: 'angkas',
      androidPackages: ['com.angkas.customer', 'com.angkas.passenger'],
      urlSchemes: ['angkas'],
      searchName: 'Angkas',
    ),
    _ProviderAppTarget(
      code: 'joyride',
      androidPackages: ['com.joyride.rider'],
      urlSchemes: ['joyride'],
      searchName: 'JoyRide Philippines',
    ),
    _ProviderAppTarget(
      code: 'moveit',
      androidPackages: [
        'com.moveit.app.customer',
        'com.moveit.app',
        'com.moveit.rider',
      ],
      urlSchemes: ['moveit'],
      searchName: 'Move It Philippines',
    ),
  ];

  static _ProviderAppTarget? byCode(String code) {
    for (final target in _targets) {
      if (target.code == code) return target;
    }
    return null;
  }
}
