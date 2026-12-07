import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/area.dart';
import '../../core/providers.dart';

/// 부위 ID → 컨디션. 부위 순서는 데이터의 areas 순서, 기본값은 모두 ok.
final conditionProvider =
    NotifierProvider<ConditionNotifier, Map<String, Condition>>(
      ConditionNotifier.new,
    );

class ConditionNotifier extends Notifier<Map<String, Condition>> {
  @override
  Map<String, Condition> build() => {
    for (final area in ref.watch(exerciseDataProvider).areas)
      area.id: Condition.ok,
  };

  void select(String areaId, Condition condition) {
    state = {...state, areaId: condition};
  }

  void reset() => state = build();
}

extension ConditionSelection on Map<String, Condition> {
  List<String> idsWith(Condition condition) => [
    for (final e in entries)
      if (e.value == condition) e.key,
  ];

  List<String> get stiffIds => idsWith(Condition.stiff);
  List<String> get painIds => idsWith(Condition.pain);
}
