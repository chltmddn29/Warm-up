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
