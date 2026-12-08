import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warm_up/core/constants/texts.dart';

import '../helpers.dart';

void main() {
  final data = loadTestExerciseData();

  /// 컨디션 체크에서 시연 조합(발목 뻐근 + 허리 아파요)을 고르고 루틴으로 간다.
  Future<void> startDemoRoutine(
    WidgetTester tester,
    FakeWarmupApi api, {
    FakeScreenAwake? screenAwake,
  }) async {
    await pumpApp(
      tester,
      api: api,
      initialLocation: '/condition',
      screenAwake: screenAwake,
    );
    await tester.tap(find.byKey(const Key('condition_ankle_stiff')));
    await tester.tap(find.byKey(const Key('condition_waist_pain')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('condition_submit')));
    await tester.pump(); // 화면 전환 시작
    await tester.pump(const Duration(milliseconds: 500)); // 전환·루틴 로드
  }

  testWidgets('루틴 진행: 첫 동작, 건너뛴 부위 안내, 일시정지, 다음', (tester) async {
    await startDemoRoutine(tester, FakeWarmupApi(data));

    expect(find.byKey(const Key('routine_progress')), findsOneWidget);
    expect(find.text('1 / 9'), findsOneWidget);
    expect(find.text('제자리 가볍게 뛰기'), findsOneWidget);
    expect(find.byKey(const Key('routine_figure')), findsOneWidget);
    expect(find.text('다음: 손목·발목 돌리기'), findsOneWidget);
    expect(find.text('허리를 쓰는 동작은 오늘 건너뛰었어요.'), findsOneWidget);
    expect(find.text(AppTexts.stopIfPain), findsOneWidget);
    expect(find.text(AppTexts.offlineRoutine), findsNothing);

    await tester.tap(find.byKey(const Key('routine_pause')));
    await tester.pump();
    expect(find.text('계속'), findsOneWidget);

    await tester.tap(find.byKey(const Key('routine_next')));
    await tester.pump();
    expect(find.text('2 / 9'), findsOneWidget);
    expect(find.text('손목·발목 돌리기'), findsOneWidget);

    await unmountApp(tester);
  });

  testWidgets('루틴 진행 중에만 화면 꺼짐 방지가 켜진다', (tester) async {
    final screenAwake = FakeScreenAwake();
    await startDemoRoutine(
      tester,
      FakeWarmupApi(data),
      screenAwake: screenAwake,
    );
    expect(screenAwake.enabled, isTrue);

    for (var i = 0; i < 9; i++) {
      await tester.tap(find.byKey(const Key('routine_next')));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text('워밍업 완료'), findsOneWidget);
    expect(screenAwake.enabled, isFalse);
    await unmountApp(tester);
  });

  testWidgets('서버가 실패하면 내장 루틴과 오프라인 안내', (tester) async {
    await startDemoRoutine(tester, FakeWarmupApi(data, failRoutine: true));

    expect(find.text(AppTexts.offlineRoutine), findsOneWidget);
    expect(find.text('1 / 9'), findsOneWidget);

    // 안내가 떠 있는 동안에도 아래 버튼을 누를 수 있어야 한다.
    await tester.tap(find.byKey(const Key('routine_next')));
    await tester.pump();
    expect(find.text(AppTexts.offlineRoutine), findsOneWidget);
    expect(find.text('2 / 9'), findsOneWidget);

    await unmountApp(tester);
  });

  testWidgets('끝까지 넘기면 완료 화면에서 기록을 저장한다', (tester) async {
    final api = FakeWarmupApi(data);
    await startDemoRoutine(tester, api);

    for (var i = 0; i < 9; i++) {
      await tester.tap(find.byKey(const Key('routine_next')));
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(find.text('워밍업 완료'), findsOneWidget);
    expect(find.text('9개'), findsOneWidget);
    expect(find.text('발목 뻐근해요\n허리 아파요'), findsOneWidget);
    expect(find.text(AppTexts.sessionSaved), findsOneWidget);
    expect(find.text(AppTexts.notMedical), findsOneWidget);
    expect(api.savedSessions.single.stiff, ['ankle']);
    expect(api.savedSessions.single.pain, ['waist']);

    await tester.tap(find.byKey(const Key('complete_home')));
    await tester.pumpAndSettle();
    expect(find.text('워밍업 시작'), findsOneWidget);
    await unmountApp(tester);
  });

  testWidgets('기록 저장이 실패하면 안내만 한다', (tester) async {
    final api = FakeWarmupApi(data, failSession: true);
    await startDemoRoutine(tester, api);

    for (var i = 0; i < 9; i++) {
      await tester.tap(find.byKey(const Key('routine_next')));
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.sessionSaveFailed), findsOneWidget);
    await unmountApp(tester);
  });
}
