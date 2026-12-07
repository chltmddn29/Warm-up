import 'package:dio/dio.dart';

/// `--dart-define=API_BASE_URL=https://...`로 바꾼다.
/// 기본값은 USB 개발용 (`adb reverse tcp:8000 tcp:8000`).
const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:8000',
);

Dio createDio({required String baseUrl, required String deviceId}) => Dio(
  BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 3),
    receiveTimeout: const Duration(seconds: 5),
    sendTimeout: const Duration(seconds: 5),
    headers: {'X-Device-Id': deviceId},
  ),
);
