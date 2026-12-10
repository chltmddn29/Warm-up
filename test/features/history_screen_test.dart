import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warm_up/core/models/session.dart';

import '../helpers.dart';

void main() {
  final data = loadTestExerciseData();

  testWidgets('홈에서 지난 기록으로 가고, 기록이 없으면 안내한다', (tester) async {
    final api = FakeWarmupApi(data);
    await pumpApp(tester, api: api);
    // 홈을 열면 잠든 서버를 미리 깨운다.
    expect(api.wakeCalls, 1);
    await tester.tap(find.byKey(const Key('home_history')));
    await tester.pumpAndSettle();

    expect(find.text('지난 워밍업'), findsOneWidget);
    expect(find.textContaining('아직 기록이 없어요'), findsOneWidget);
  });

  testWidgets('기록을 최근 순으로 날짜·시간·상태와 함께 보여준다', (tester) async {
    final api = FakeWarmupApi(data)
      ..savedSessions.addAll([
        SessionRequest(
          matchTime: null,
          stiff: const [],
          pain: const [],
          totalSeconds: 300,
          completedAt: DateTime(2026, 12, 7, 17, 21),
        ),
        SessionRequest(
          matchTime: DateTime(2026, 12, 11, 19, 0),
          stiff: const ['ankle'],
          pain: const ['waist'],
          totalSeconds: 330,
          completedAt: DateTime(2026, 12, 11, 18, 55),
        ),
      ]);
    await pumpApp(tester, api: api, initialLocation: '/history');
    await tester.pumpAndSettle();

    expect(find.text('12월 11일 (금) 18:55'), findsOneWidget);
    expect(find.text('5분 30초'), findsOneWidget);
    expect(find.text('발목 뻐근해요 · 허리 아파요'), findsOneWidget);
    expect(find.text('경기 19:00'), findsOneWidget);
    expect(find.text('12월 7일 (월) 17:21'), findsOneWidget);
    expect(find.text('모두 괜찮아요'), findsOneWidget);

    final newer = tester.getTopLeft(find.byKey(const Key('history_item_2')));
    final older = tester.getTopLeft(find.byKey(const Key('history_item_1')));
    expect(newer.dy, lessThan(older.dy));
  });

  testWidgets('불러오기에 실패하면 다시 시도할 수 있다', (tester) async {
    final api = FakeWarmupApi(data)..failHistory = true;
    await pumpApp(tester, api: api, initialLocation: '/history');
    await tester.pumpAndSettle();
    expect(find.text('기록을 불러오지 못했어요.'), findsOneWidget);

    api.failHistory = false;
    await tester.tap(find.byKey(const Key('history_retry')));
    await tester.pumpAndSettle();
    expect(find.textContaining('아직 기록이 없어요'), findsOneWidget);
  });
}
