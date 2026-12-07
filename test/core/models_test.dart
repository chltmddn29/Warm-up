import 'package:flutter_test/flutter_test.dart';
import 'package:warm_up/core/format.dart';
import 'package:warm_up/core/models/routine.dart';
import 'package:warm_up/core/models/session.dart';

void main() {
  test('Routine.fromJson은 서버 응답을 읽는다 (area null 포함)', () {
    final routine = Routine.fromJson({
      'total_seconds': 75,
      'steps': [
        {
          'id': 'jog',
          'name': '제자리 가볍게 뛰기',
          'seconds': 45,
          'description': '설명',
          'caution': '주의',
          'type': 'common',
          'area': null,
          'source': '직접 작성',
        },
        {
          'id': 'ankle_pull_push',
          'name': '발목 당기고 밀기',
          'seconds': 30,
          'description': '설명',
          'caution': '주의',
          'type': 'area',
          'area': 'ankle',
          'source': '직접 작성',
        },
      ],
      'notices': [
        {'area': 'waist', 'message': '상담 안내'},
      ],
    });
    expect(routine.totalSeconds, 75);
    expect(routine.steps.first.isCommon, isTrue);
    expect(routine.steps.first.area, isNull);
    expect(routine.steps.last.area, 'ankle');
    expect(routine.notices.single.area, 'waist');
  });

  test('SessionRequest.toJson은 API 명세 키를 쓴다', () {
    final json = SessionRequest(
      matchTime: null,
      stiff: const ['ankle'],
      pain: const [],
      totalSeconds: 330,
      completedAt: DateTime(2026, 12, 11, 18, 55),
    ).toJson();
    expect(
      json.keys,
      containsAll([
        'match_time',
        'stiff',
        'pain',
        'total_seconds',
        'completed_at',
      ]),
    );
    expect(json['completed_at'], startsWith('2026-12-11T18:55'));
  });

  test('시간 표시', () {
    expect(formatDuration(330), '5분 30초');
    expect(formatDuration(60), '1분');
    expect(formatDuration(45), '45초');
    expect(formatClock(65), '1:05');
    expect(formatTime(DateTime(2026, 1, 1, 9, 5)), '09:05');
  });

  test('조사 선택', () {
    expect(topicParticle('허리'), '는');
    expect(topicParticle('발목'), '은');
    expect(objectParticle('허리'), '를');
    expect(objectParticle('발목'), '을');
  });
}
