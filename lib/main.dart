import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/device/device_id.dart';
import 'core/providers.dart';
import 'core/routine/exercise_data.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final deviceId = await loadOrCreateDeviceId(prefs);
  final exerciseData = await ExerciseData.load(rootBundle);

  runApp(
    ProviderScope(
      overrides: [
        deviceIdProvider.overrideWithValue(deviceId),
        exerciseDataProvider.overrideWithValue(exerciseData),
      ],
      child: const WarmupApp(),
    ),
  );
}
