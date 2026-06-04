import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/app/app.dart';
import 'package:rydar/data/storage/saved_places_storage.dart';
import 'package:rydar/state/profile_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final savedPlacesStorage = await SavedPlacesStorage.create();

  runApp(
    ProviderScope(
      overrides: [
        savedPlacesStorageProvider.overrideWithValue(savedPlacesStorage),
      ],
      child: const RydarApp(),
    ),
  );
}
