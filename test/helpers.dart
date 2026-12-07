import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:warm_up/app.dart';
import 'package:warm_up/core/api/warmup_api.dart';
import 'package:warm_up/core/device/screen_awake.dart';
import 'package:warm_up/core/models/routine.dart';
import 'package:warm_up/core/models/session.dart';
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

  @override
  Future<int> postSession(SessionRequest request) async {
    if (failSession) throw Exception('저장 실패');
    savedSessions.add(request);
    return savedSessions.length;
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

List<Override> testOverrides(
  ExerciseData data,
  FakeWarmupApi api, {
  FakeScreenAwake? screenAwake,
}) => [
  exerciseDataProvider.overrideWithValue(data),
  deviceIdProvider.overrideWithValue('test-device'),
  apiProvider.overrideWithValue(api),
  screenAwakeProvider.overrideWithValue(screenAwake ?? FakeScreenAwake()),
];

/// 폰 크기 화면으로 앱을 띄운다.
Future<void> pumpApp(
  WidgetTester tester, {
  required FakeWarmupApi api,
  String initialLocation = '/',
  FakeScreenAwake? screenAwake,
}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: testOverrides(api.data, api, screenAwake: screenAwake),
      child: WarmupApp(initialLocation: initialLocation),
    ),
  );
  await tester.pump();
}

/// 주기 타이머가 남지 않게 앱을 내린다.
Future<void> unmountApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
}
