import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warm_up/core/constants/texts.dart';

import '../helpers.dart';

void main() {
  final data = loadTestExerciseData();

  testWidgets('6부위 기본값은 괜찮아요이고 안전 문구가 있다', (tester) async {
    await pumpApp(
      tester,
      api: FakeWarmupApi(data),
      initialLocation: '/condition',
    );

    for (final area in data.areas) {
      expect(find.text(area.name), findsOneWidget);
      final ok = tester.getSemantics(
        find.byKey(Key('condition_${area.id}_ok')),
      );
      expect(ok.flagsCollection.isSelected, Tristate.isTrue);
    }
    expect(find.text(AppTexts.stopIfPain), findsOneWidget);
    expect(find.text(AppTexts.notMedical), findsOneWidget);
    expect(find.byKey(const Key('condition_pain_notice')), findsNothing);
  });

  testWidgets('아파요를 고르면 상담 안내가 나온다', (tester) async {
    await pumpApp(
      tester,
      api: FakeWarmupApi(data),
      initialLocation: '/condition',
    );

    await tester.tap(find.byKey(const Key('condition_waist_pain')));
    await tester.pump();

    final notice = find.byKey(const Key('condition_pain_notice'));
    expect(notice, findsOneWidget);
    expect(
      find.descendant(of: notice, matching: find.textContaining('허리는 무리하지 말고')),
      findsOneWidget,
    );
    final pain = tester.getSemantics(
      find.byKey(const Key('condition_waist_pain')),
    );
    expect(pain.flagsCollection.isSelected, Tristate.isTrue);
  });
}
