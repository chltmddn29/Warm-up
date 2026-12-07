import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warm_up/core/constants/texts.dart';

import '../helpers.dart';

void main() {
  final data = loadTestExerciseData();

  testWidgets('경기 시간이 없으면 안내하고, 시작하면 컨디션 체크로 간다', (tester) async {
    await pumpApp(tester, api: FakeWarmupApi(data));

    expect(find.text('경기 시간을\n정해 주세요'), findsOneWidget);
    expect(find.text('경기 시간 정하기'), findsOneWidget);
    expect(find.text(AppTexts.notMedical), findsOneWidget);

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
}
