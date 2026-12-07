import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/device/device_id.dart';
import 'core/notifications/match_alarm.dart';
import 'core/providers.dart';
import 'core/routine/exercise_data.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final deviceId = await loadOrCreateDeviceId(prefs);
  final exerciseData = await ExerciseData.load(rootBundle);
  final matchAlarm = LocalMatchAlarm();
  try {
    await matchAlarm.init();
  } catch (e) {
    // 알림은 선택 기능이라 초기화에 실패해도 앱은 그대로 쓴다.
    debugPrint('알림 초기화 실패: $e');
  }

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        matchAlarmProvider.overrideWithValue(matchAlarm),
        deviceIdProvider.overrideWithValue(deviceId),
        exerciseDataProvider.overrideWithValue(exerciseData),
      ],
      child: const WarmupApp(),
    ),
  );
}
