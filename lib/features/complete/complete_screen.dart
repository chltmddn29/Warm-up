import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/texts.dart';
import '../../core/format.dart';
import '../../core/models/area.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/footnote.dart';
import '../../core/widgets/info_row.dart';
import '../../core/widgets/notice_box.dart';
import '../condition/condition_providers.dart';
import 'complete_providers.dart';

/// ④ 완료 (F-06).
class CompleteScreen extends ConsumerWidget {
  const CompleteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workout = ref.watch(completedWorkoutProvider);
    final data = ref.watch(exerciseDataProvider);
    final save = ref.watch(sessionSaveProvider);

    final conditionLines = [
      for (final a in data.areas)
        if (workout != null && workout.conditions[a.id] != Condition.ok)
          '${a.name} ${workout.conditions[a.id]!.label}',
    ];
    final painNames = [
      for (final a in data.areas)
        if (workout?.conditions[a.id] == Condition.pain) a.name,
    ];

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '워밍업',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(top: 48),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: const BoxDecoration(
                          color: AppColors.accent,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        '워밍업 완료',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        '경기 잘 즐기세요.',
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.subText,
                        ),
                      ),
                      const SizedBox(height: 32),
                      InfoTable(
                        children: [
                          InfoRow(
                            label: '소요 시간',
                            value: Text(
                              formatDuration(workout?.elapsedSeconds ?? 0),
                              key: const Key('complete_elapsed'),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                fontFeatures: tabularFigures,
                              ),
                            ),
                          ),
                          InfoRow(
                            label: '동작',
                            value: Text('${workout?.stepCount ?? 0}개'),
                          ),
                          InfoRow(
                            label: '오늘 상태',
                            value: Text(
                              conditionLines.isEmpty
                                  ? '모두 괜찮아요'
                                  : conditionLines.join('\n'),
                            ),
                          ),
                        ],
                      ),
                      if (painNames.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        NoticeBox(
                          '${painNames.join(', ')}${topicParticle(painNames.last)} '
                          '${AppTexts.consult} ${AppTexts.stopIfPainInMatch}',
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                switch (save) {
                  AsyncData() => AppTexts.sessionSaved,
                  AsyncError() => AppTexts.sessionSaveFailed,
                  _ => AppTexts.sessionSaving,
                },
                key: const Key('complete_save_status'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: AppColors.subText),
              ),
              const SizedBox(height: 14),
              FilledButton(
                key: const Key('complete_home'),
                onPressed: () {
                  ref.read(conditionProvider.notifier).reset();
                  context.go('/');
                },
                child: const Text('홈으로'),
              ),
              const SizedBox(height: 14),
              const NotMedicalFootnote(),
            ],
          ),
        ),
      ),
    );
  }
}
