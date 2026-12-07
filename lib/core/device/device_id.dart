import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

const _deviceIdKey = 'device_id';

/// 기록 구분용 기기 ID. 처음 실행 때 만들어 저장하고 이후 재사용한다.
Future<String> loadOrCreateDeviceId(SharedPreferences prefs) async {
  final saved = prefs.getString(_deviceIdKey);
  if (saved != null) return saved;
  final id = const Uuid().v4();
  await prefs.setString(_deviceIdKey, id);
  return id;
}
