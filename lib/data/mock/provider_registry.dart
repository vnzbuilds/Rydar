import 'package:flutter/material.dart';
import 'package:rydar/core/constants/app_icons.dart';

class ProviderDefinition {
  const ProviderDefinition({
    required this.code,
    required this.name,
    required this.rideType,
    required this.brandColor,
    required this.icon,
    required this.logoAsset,
    this.inspiredBy,
  });

  final String code;
  final String name;
  final String rideType;
  final Color brandColor;
  final IconData icon;
  final String logoAsset;
  final String? inspiredBy;
}

abstract final class ProviderRegistry {
  static const motorcycleProviders = [
    ProviderDefinition(
      code: 'angkas',
      name: 'Angkas',
      rideType: 'MotoTaxi Cash Estimate',
      brandColor: Color(0xFF22D3EE),
      icon: Icons.two_wheeler,
      logoAsset: AppIcons.angkas,
    ),
    ProviderDefinition(
      code: 'joyride',
      name: 'JoyRide',
      rideType: 'MotoTaxi Cash Estimate',
      brandColor: Color(0xFFFB923C),
      icon: Icons.moped,
      logoAsset: AppIcons.joyride,
    ),
    ProviderDefinition(
      code: 'moveit',
      name: 'Move It',
      rideType: 'MotoTaxi Cash Estimate',
      brandColor: Color(0xFF34D399),
      icon: Icons.electric_moped,
      logoAsset: AppIcons.moveit,
    ),
  ];

  static const carProviders = <ProviderDefinition>[];

  static ProviderDefinition? byCode(String code) {
    for (final p in [...motorcycleProviders, ...carProviders]) {
      if (p.code == code) return p;
    }
    return null;
  }
}
