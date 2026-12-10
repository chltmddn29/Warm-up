import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warm_up/app.dart';
import 'package:warm_up/core/api/warmup_api.dart';
import 'package:warm_up/core/device/screen_awake.dart';
import 'package:warm_up/core/models/routine.dart';
import 'package:warm_up/core/models/session.dart';
import 'package:warm_up/core/notifications/match_alarm.dart';
import 'package:warm_up/core/providers.dart';
import 'package:warm_up/core/routine/exercise_data.dart';
import 'package:warm_up/core/routine/routine_builder.dart';

ExerciseData loadTestExerciseData() => ExerciseData.fromJson(
  jsonDecode(File(exerciseAssetPath).readAsStringSync())
      as Map<String, dynamic>,
);

/// 네트워크 없이 쓰는 가짜 API. 실패 여부를 바꿀 수 있다.
class FakeWarmupApi implements WarmupApi {
  FakeWarmupApi(
    this.data, {
    this.failRoutine = false,
    this.failSession = false,
  });

  final ExerciseData data;
  bool failRoutine;
  bool failSession;
  final List<SessionRequest> savedSessions = [];

  @override
  Future<Routine> getRoutine({
    required List<String> stiff,
    required List<String> pain,
  }) async {
    if (failRoutine) throw Exception('서버 실패');
    return buildRoutine(data, stiff: stiff, pain: pain);
  }

  bool failHistory = false;
  int wakeCalls = 0;

  @override
  Future<void> wake() async => wakeCalls++;

  @override
  Future<int> postSession(SessionRequest request) async {
    if (failSession) throw Exception('저장 실패');
    savedSessions.add(request);
    return savedSessions.length;
  }

  @override
  Future<List<SessionRecord>> getSessions() async {
    if (failHistory) throw Exception('조회 실패');
    return [
      for (final (i, s) in savedSessions.indexed.toList().reversed)
        SessionRecord(
          id: i + 1,
          matchTime: s.matchTime,
          stiff: s.stiff,
          pain: s.pain,
          totalSeconds: s.totalSeconds,
          completedAt: s.completedAt,
        ),
    ];
  }
}

/// 화면 꺼짐 방지 호출을 기록만 하는 가짜.
class FakeScreenAwake implements ScreenAwake {
  bool enabled = false;

  @override
  Future<void> enable() async => enabled = true;

  @override
  Future<void> disable() async => enabled = false;
}

/// 알림 예약을 기록만 하는 가짜.
class FakeMatchAlarm implements MatchAlarm {
  FakeMatchAlarm({this.grantPermission = true});

  bool grantPermission;
  DateTime? scheduledAt;
  int permissionRequests = 0;

  @override
  Future<void> init() async {}

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return grantPermission;
  }

  @override
  Future<void> schedule(DateTime at) async => scheduledAt = at;

  @override
  Future<void> cancel() async => scheduledAt = null;
}

/// 저장소 초기값을 넣은 SharedPreferences.
Future<SharedPreferences> testPrefs([Map<String, Object> values = const {}]) {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

List<Override> testOverrides(
  ExerciseData data,
  FakeWarmupApi api, {
  required SharedPreferences prefs,
  FakeScreenAwake? screenAwake,
  FakeMatchAlarm? matchAlarm,
}) => [
  exerciseDataProvider.overrideWithValue(data),
  deviceIdProvider.overrideWithValue('test-device'),
  apiProvider.overrideWithValue(api),
  sharedPreferencesProvider.overrideWithValue(prefs),
  matchAlarmProvider.overrideWithValue(matchAlarm ?? FakeMatchAlarm()),
  screenAwakeProvider.overrideWithValue(screenAwake ?? FakeScreenAwake()),
];

/// 폰 크기 화면으로 앱을 띄운다.
Future<void> pumpApp(
  WidgetTester tester, {
  required FakeWarmupApi api,
  String initialLocation = '/',
  FakeScreenAwake? screenAwake,
  FakeMatchAlarm? matchAlarm,
  Map<String, Object> prefs = const {},
}) async {
  final sharedPrefs = await testPrefs(prefs);
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: testOverrides(
        api.data,
        api,
        prefs: sharedPrefs,
        screenAwake: screenAwake,
        matchAlarm: matchAlarm,
      ),
      child: WarmupApp(initialLocation: initialLocation),
    ),
  );
  await tester.pump();
}

/// 주기 타이머가 남지 않게 앱을 내린다.
Future<void> unmountApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
}
