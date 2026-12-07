import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/area.dart';
import '../models/routine.dart';

const exerciseAssetPath = 'assets/data/exercises.json';

/// 루틴 조합 규칙 수치 (`exercises.json`의 `rules`).
class RoutineRules {
  const RoutineRules({
    required this.maxTotalSeconds,
    required this.minCommonSeconds,
    required this.areaStepsPerStiffArea,
  });

  factory RoutineRules.fromJson(Map<String, dynamic> json) => RoutineRules(
    maxTotalSeconds: json['max_total_seconds'] as int,
    minCommonSeconds: json['min_common_seconds'] as int,
    areaStepsPerStiffArea: json['area_steps_per_stiff_area'] as int,
  );

  final int maxTotalSeconds;
  final int minCommonSeconds;
  final int areaStepsPerStiffArea;
}

/// 데이터 파일의 동작. 응답용 [RoutineStep]에 건너뛰기 계산용 [uses]가 더해진다.
class ExerciseStep {
  const ExerciseStep({required this.step, required this.uses});

  factory ExerciseStep.fromJson(Map<String, dynamic> json) => ExerciseStep(
    step: RoutineStep.fromJson(json),
    uses: [for (final u in json['uses'] as List) u as String],
  );

  final RoutineStep step;
  final List<String> uses;
}

/// 앱에 내장된 동작 데이터 (서버 `server/data/exercises.json`의 복사본).
class ExerciseData {
  const ExerciseData({
    required this.rules,
    required this.painNotice,
    required this.areas,
    required this.steps,
  });

  factory ExerciseData.fromJson(Map<String, dynamic> json) => ExerciseData(
    rules: RoutineRules.fromJson(json['rules'] as Map<String, dynamic>),
    painNotice: json['pain_notice'] as String,
    areas: [
      for (final a in json['areas'] as List)
        Area.fromJson(a as Map<String, dynamic>),
    ],
    steps: [
      for (final s in json['steps'] as List)
        ExerciseStep.fromJson(s as Map<String, dynamic>),
    ],
  );

  final RoutineRules rules;
  final String painNotice;
  final List<Area> areas;
  final List<ExerciseStep> steps;

  String areaName(String id) => areas
      .firstWhere(
        (a) => a.id == id,
        orElse: () => Area(id: id, name: id),
      )
      .name;

  static Future<ExerciseData> load(AssetBundle bundle) async {
    final text = await bundle.loadString(exerciseAssetPath);
    return ExerciseData.fromJson(jsonDecode(text) as Map<String, dynamic>);
  }
}
