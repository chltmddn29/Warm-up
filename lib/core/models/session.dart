/// `POST /sessions` 요청 바디.
class SessionRequest {
  const SessionRequest({
    required this.matchTime,
    required this.stiff,
    required this.pain,
    required this.totalSeconds,
    required this.completedAt,
  });

  final DateTime? matchTime;
  final List<String> stiff;
  final List<String> pain;
  final int totalSeconds;
  final DateTime completedAt;

  Map<String, dynamic> toJson() => {
    'match_time': matchTime?.toIso8601String(),
    'stiff': stiff,
    'pain': pain,
    'total_seconds': totalSeconds,
    'completed_at': completedAt.toIso8601String(),
  };
}

/// `GET /sessions`의 기록 하나.
class SessionRecord {
  const SessionRecord({
    required this.id,
    required this.matchTime,
    required this.stiff,
    required this.pain,
    required this.totalSeconds,
    required this.completedAt,
  });

  factory SessionRecord.fromJson(Map<String, dynamic> json) => SessionRecord(
    id: json['id'] as int,
    matchTime: json['match_time'] == null
        ? null
        : DateTime.parse(json['match_time'] as String),
    stiff: (json['stiff'] as List).cast<String>(),
    pain: (json['pain'] as List).cast<String>(),
    totalSeconds: json['total_seconds'] as int,
    completedAt: DateTime.parse(json['completed_at'] as String),
  );

  final int id;
  final DateTime? matchTime;
  final List<String> stiff;
  final List<String> pain;
  final int totalSeconds;
  final DateTime completedAt;
}
