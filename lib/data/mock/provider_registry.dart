import 'package:flutter/material.dart';
class ProviderDefinition {
  const ProviderDefinition({
    required this.code,
    required this.name,
    required this.rideType,
    required this.brandColor,
    required this.icon,
    this.inspiredBy,
  });

  final String code;
  final String name;
  final String rideType;
  final Color brandColor;
  final IconData icon;
  final String? inspiredBy;
}

abstract final class ProviderRegistry {
  static const motorcycleProviders = [
    ProviderDefinition(
      code: 'sangka',
      name: 'Sangka',
      rideType: 'MotoTaxi Standard',
      brandColor: Color(0xFF22D3EE),
      icon: Icons.two_wheeler,
      inspiredBy: 'Figma Make source',
    ),
    ProviderDefinition(
      code: 'pick',
      name: 'Pick',
      rideType: 'Moto Premium',
      brandColor: Color(0xFFA78BFA),
      icon: Icons.electric_moped,
      inspiredBy: 'Figma Make source',
    ),
    ProviderDefinition(
      code: 'happyride',
      name: 'HappyRide',
      rideType: 'Moto Economy',
      brandColor: Color(0xFFFB923C),
      icon: Icons.moped,
      inspiredBy: 'Figma Make source',
    ),
  ];

  static const carProviders = [
    ProviderDefinition(
      code: 'movethem',
      name: 'MoveTHEM',
      rideType: 'Sedan Standard',
      brandColor: Color(0xFF60A5FA),
      icon: Icons.directions_car_filled,
      inspiredBy: 'Figma Make source',
    ),
    ProviderDefinition(
      code: 'drivein',
      name: 'DriveIn',
      rideType: 'Standard Car',
      brandColor: Color(0xFF34D399),
      icon: Icons.local_taxi,
      inspiredBy: 'Figma Make source',
    ),
    ProviderDefinition(
      code: 'peekride',
      name: 'PeekRide',
      rideType: 'XL SUV 6-Seater',
      brandColor: Color(0xFF22D3EE),
      icon: Icons.airport_shuttle,
      inspiredBy: 'Figma Make source',
    ),
  ];

  static ProviderDefinition? byCode(String code) {
    for (final p in [...motorcycleProviders, ...carProviders]) {
      if (p.code == code) return p;
    }
    return null;
  }
}
