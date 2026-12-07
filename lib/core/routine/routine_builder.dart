import 'dart:math';

import '../models/routine.dart';
import 'exercise_data.dart';

/// 서버 `server/routine.py`의 `build_routine`과 같은 규칙으로 루틴을 만든다.
///
/// 서버가 실패했을 때 쓰는 오프라인 계산이다. 규칙을 바꾸면 서버 코드와
/// `test/fixtures/routine_cases.json`도 함께 고친다. 알 수 없는 부위 ID는 무시한다.
Routine buildRoutine(
  ExerciseData data, {
  required List<String> stiff,
  required List<String> pain,
}) {
  final rules = data.rules;
  final validIds = [for (final a in data.areas) a.id];
  final painSet = pain.where(validIds.contains).toSet();

  // 같은 부위가 둘 다 있으면 pain 우선. 부위 순서는 areas 순서를 따른다.
  final stiffAreas = [
    for (final id in validIds)
      if (stiff.contains(id) && !painSet.contains(id)) id,
  ];
  final painAreas = [
    for (final id in validIds)
      if (painSet.contains(id)) id,
  ];

  bool usable(ExerciseStep s) => !s.uses.any(painSet.contains);

  final common = [
    for (final s in data.steps)
      if (s.step.isCommon && usable(s)) s.step,
  ];
  final areaCandidates = {
    for (final area in stiffAreas)
      area: [
        for (final s in data.steps)
          if (!s.step.isCommon && s.step.area == area && usable(s)) s.step,
      ],
  };

  // 부위당 보강 2개를 넣되, 공통 동작을 최소 시간으로 줄여도 넘치면 1개로 줄인다.
  final minCommon = rules.minCommonSeconds * common.length;
  var perArea = rules.areaStepsPerStiffArea;
  while (perArea > 1) {
    final areaTotal = _sum(
      areaCandidates.values.expand((c) => c.take(perArea)),
    );
    if (minCommon + areaTotal <= rules.maxTotalSeconds) break;
    perArea--;
  }
  final areaSteps = [for (final c in areaCandidates.values) ...c.take(perArea)];

  // 총 시간이 넘치면 공통 동작 시간을 비율대로 줄인다 (5초 단위 내림, 최소 시간 보장).
  var commonSeconds = [for (final s in common) s.seconds];
  final areaTotal = _sum(areaSteps);
  final commonTotal = commonSeconds.fold(0, (a, b) => a + b);
  if (commonTotal + areaTotal > rules.maxTotalSeconds &&
      commonSeconds.isNotEmpty) {
    final ratio = (rules.maxTotalSeconds - areaTotal) / commonTotal;
    commonSeconds = [
      for (final sec in commonSeconds)
        max(rules.minCommonSeconds, (sec * ratio).floor() ~/ 5 * 5),
    ];
  }

  final steps = [
    for (var i = 0; i < common.length; i++)
      common[i].copyWith(seconds: commonSeconds[i]),
    ...areaSteps,
  ];

  return Routine(
    totalSeconds: _sum(steps),
    steps: steps,
    notices: [
      for (final area in painAreas)
        Notice(area: area, message: data.painNotice),
    ],
  );
}

int _sum(Iterable<RoutineStep> steps) => steps.fold(0, (a, s) => a + s.seconds);
