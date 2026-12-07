/// 루틴의 동작 하나. `type`은 `common`(공통) 또는 `area`(부위 보강).
class RoutineStep {
  const RoutineStep({
    required this.id,
    required this.name,
    required this.seconds,
    required this.description,
    required this.caution,
    required this.type,
    required this.area,
    required this.source,
  });

  factory RoutineStep.fromJson(Map<String, dynamic> json) => RoutineStep(
    id: json['id'] as String,
    name: json['name'] as String,
    seconds: json['seconds'] as int,
    description: json['description'] as String,
    caution: json['caution'] as String,
    type: json['type'] as String,
    area: json['area'] as String?,
    source: json['source'] as String,
  );

  final String id;
  final String name;
  final int seconds;
  final String description;
  final String caution;
  final String type;
  final String? area;
  final String source;

  bool get isCommon => type == 'common';

  RoutineStep copyWith({int? seconds}) => RoutineStep(
    id: id,
    name: name,
    seconds: seconds ?? this.seconds,
    description: description,
    caution: caution,
    type: type,
    area: area,
    source: source,
  );
}

/// 통증 부위 안내.
class Notice {
  const Notice({required this.area, required this.message});

  factory Notice.fromJson(Map<String, dynamic> json) =>
      Notice(area: json['area'] as String, message: json['message'] as String);

  final String area;
  final String message;
}

/// `GET /routines` 응답.
class Routine {
  const Routine({
    required this.totalSeconds,
    required this.steps,
    required this.notices,
  });

  factory Routine.fromJson(Map<String, dynamic> json) => Routine(
    totalSeconds: json['total_seconds'] as int,
    steps: [
      for (final s in json['steps'] as List)
        RoutineStep.fromJson(s as Map<String, dynamic>),
    ],
    notices: [
      for (final n in json['notices'] as List)
        Notice.fromJson(n as Map<String, dynamic>),
    ],
  );

  final int totalSeconds;
  final List<RoutineStep> steps;
  final List<Notice> notices;
}

/// 루틴과 출처. 서버가 실패해 내장 데이터로 계산했으면 [isOffline]이 true.
class RoutineResult {
  const RoutineResult({required this.routine, required this.isOffline});

  final Routine routine;
  final bool isOffline;
}
