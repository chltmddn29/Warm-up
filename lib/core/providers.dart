import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api/api_client.dart';
import 'api/warmup_api.dart';
import 'device/screen_awake.dart';
import 'notifications/match_alarm.dart';
import 'routine/exercise_data.dart';

/// main()에서 앱 시작 전에 불러와 override한다. 테스트도 override한다.
final exerciseDataProvider = Provider<ExerciseData>(
  (ref) => throw UnimplementedError('main()에서 override 필요'),
);

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('main()에서 override 필요'),
);

final matchAlarmProvider = Provider<MatchAlarm>(
  (ref) => throw UnimplementedError('main()에서 override 필요'),
);

final deviceIdProvider = Provider<String>(
  (ref) => throw UnimplementedError('main()에서 override 필요'),
);

final apiProvider = Provider<WarmupApi>(
  (ref) => WarmupApi(
    createDio(baseUrl: apiBaseUrl, deviceId: ref.watch(deviceIdProvider)),
  ),
);

final screenAwakeProvider = Provider<ScreenAwake>((ref) => const ScreenAwake());
