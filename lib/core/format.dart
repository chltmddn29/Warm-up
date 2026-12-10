/// 125 → "2분 5초", 60 → "1분", 45 → "45초".
String formatDuration(int seconds) {
  final m = seconds ~/ 60;
  final s = seconds % 60;
  if (m == 0) return '$s초';
  if (s == 0) return '$m분';
  return '$m분 $s초';
}

/// 타이머 표시. 65 → "1:05".
String formatClock(int seconds) {
  final m = seconds ~/ 60;
  final s = (seconds % 60).toString().padLeft(2, '0');
  return '$m:$s';
}

/// 경기까지 남은 시간 문구. 남은 초를 분으로 올림해서, 10분 30초 남았으면 "11분"이라고 한다.
/// 경기 시간은 분 단위라 시계의 분 차이와 같아진다 (18:50에 19:00 경기면 "10분").
String formatRemaining(DateTime time, DateTime now) {
  final seconds = time.difference(now).inSeconds;
  if (seconds <= 0) return '경기가 곧 시작해요.';
  final minutes = (seconds + 59) ~/ 60;
  final h = minutes ~/ 60;
  final m = minutes % 60;
  final left = h == 0 ? '$m분' : (m == 0 ? '$h시간' : '$h시간 $m분');
  return '경기까지 $left 남았어요.';
}

/// 19:05 → "19:05".
String formatTime(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// 한글 이름 뒤 "은/는" 선택 (받침 있으면 "은").
String topicParticle(String word) {
  if (word.isEmpty) return '는';
  final code = word.codeUnitAt(word.length - 1);
  if (code < 0xAC00 || code > 0xD7A3) return '는';
  return (code - 0xAC00) % 28 == 0 ? '는' : '은';
}

/// 한글 이름 뒤 "을/를" 선택.
String objectParticle(String word) => topicParticle(word) == '은' ? '을' : '를';

const _weekdays = ['월', '화', '수', '목', '금', '토', '일'];

/// "12월 7일 (월) 17:21".
String formatDateTime(DateTime t) =>
    '${t.month}월 ${t.day}일 (${_weekdays[t.weekday - 1]}) ${formatTime(t)}';
