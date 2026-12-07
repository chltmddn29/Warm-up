import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:warm_up/core/routine/routine_builder.dart';

import '../helpers.dart';

/// 서버 pytest와 같은 fixture로 오프라인 계산이 서버와 같은지 확인한다.
void main() {
  final data = loadTestExerciseData();
  final fixture = jsonDecode(
    File('test/fixtures/routine_cases.json').readAsStringSync(),
  ) as Map<String, dynamic>;

  group('서버와 같은 루틴', () {
    for (final c in (fixture['cases'] as List).cast<Map<String, dynamic>>()) {
      test(c['name'] as String, () {
        final routine = buildRoutine(
          data,
          stiff: (c['stiff'] as List).cast<String>(),
          pain: (c['pain'] as List).cast<String>(),
        );
        final expected = c['expected'] as Map<String, dynamic>;
        expect(routine.totalSeconds, expected['total_seconds']);
        expect([
          for (final s in routine.steps) [s.id, s.seconds],
        ], expected['steps']);
        expect([for (final n in routine.notices) n.area], expected['notices']);
      });
    }
  });

  test('알 수 없는 부위는 무시한다', () {
    final routine = buildRoutine(data, stiff: ['elbow'], pain: ['neck']);
    expect(routine.steps, hasLength(8));
    expect(routine.notices, isEmpty);
  });

  test('통증 안내 문구에 금지 표현이 없다', () {
    for (final word in ['치료', '부상 방지', '예방']) {
      expect(data.painNotice.contains(word), isFalse);
    }
  });
}
