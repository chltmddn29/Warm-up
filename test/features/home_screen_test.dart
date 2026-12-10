import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warm_up/core/constants/texts.dart';

import '../helpers.dart';

void main() {
  final data = loadTestExerciseData();

  testWidgets('경기 시간이 없으면 시작하지 않고 시간을 고르라고 안내한다', (tester) async {
    await pumpApp(tester, api: FakeWarmupApi(data));

    expect(find.text('경기 시간을\n정해 주세요'), findsOneWidget);
    expect(find.text('경기 시간 정하기'), findsOneWidget);
    expect(find.text(AppTexts.notMedical), findsOneWidget);

    await tester.tap(find.byKey(const Key('home_start')));
    await tester.pumpAndSettle();
    expect(find.text('경기 시간을 선택해 주세요.'), findsOneWidget);
    expect(find.text('오늘 몸 상태는\n어때요?'), findsNothing);
  });

  testWidgets('경기 시간을 고른 뒤 시작하면 컨디션 체크로 간다', (tester) async {
    await pumpApp(tester, api: FakeWarmupApi(data));

    await tester.tap(find.byKey(const Key('home_pick_time')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('home_start')));
    await tester.pumpAndSettle();
    expect(find.text('오늘 몸 상태는\n어때요?'), findsOneWidget);
  });

  testWidgets('시간을 고르면 경기 시간과 남은 시간을 보여준다', (tester) async {
    await pumpApp(tester, api: FakeWarmupApi(data));

    await tester.tap(find.byKey(const Key('home_pick_time')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home_match_time')), findsOneWidget);
    expect(find.textContaining('남았어요'), findsOneWidget);
    expect(find.text('경기 시간 바꾸기'), findsOneWidget);
  });

  testWidgets('경기 시간 없이 알림을 켜면 안내하고 꺼진 채로 둔다', (tester) async {
    final alarm = FakeMatchAlarm();
    await pumpApp(tester, api: FakeWarmupApi(data), matchAlarm: alarm);

    expect(find.text('꺼짐'), findsOneWidget);
    await tester.tap(find.byKey(const Key('home_alarm')));
    await tester.pump();
    expect(find.text('경기 시간을 먼저 정해 주세요.'), findsOneWidget);
    expect(find.text('꺼짐'), findsOneWidget);
    expect(alarm.scheduledAt, isNull);
  });

  testWidgets('경기 시간이 있으면 알림을 켜고 알림 시각을 보여준다', (tester) async {
    final alarm = FakeMatchAlarm();
    final match = DateTime.now().add(const Duration(hours: 2));
    await pumpApp(
      tester,
      api: FakeWarmupApi(data),
      matchAlarm: alarm,
      prefs: {'match_time': match.toIso8601String()},
    );

    await tester.tap(find.byKey(const Key('home_alarm_switch')));
    await tester.pump();
    expect(find.text('켜짐'), findsOneWidget);
    expect(alarm.scheduledAt, match.subtract(const Duration(minutes: 10)));
    expect(find.byKey(const Key('home_alarm_text')), findsOneWidget);
  });

  testWidgets('알림 권한을 거부하면 안내한다', (tester) async {
    final match = DateTime.now().add(const Duration(hours: 2));
    await pumpApp(
      tester,
      api: FakeWarmupApi(data),
      matchAlarm: FakeMatchAlarm(grantPermission: false),
      prefs: {'match_time': match.toIso8601String()},
    );

    await tester.tap(find.byKey(const Key('home_alarm')));
    await tester.pump();
    expect(find.text('알림 권한이 없어 알림을 보낼 수 없어요.'), findsOneWidget);
    expect(find.text('꺼짐'), findsOneWidget);
  });
}
