import 'package:rydar/data/models/location_point.dart';

class CustomSavedPlace {
  const CustomSavedPlace({
    required this.id,
    required this.location,
  });

  final String id;
  final LocationPoint location;

  CustomSavedPlace copyWith({
    String? id,
    LocationPoint? location,
  }) {
    return CustomSavedPlace(
      id: id ?? this.id,
      location: location ?? this.location,
    );
  }
}
