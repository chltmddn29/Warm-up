import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/texts.dart';
import '../../core/format.dart';
import '../../core/models/area.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/footnote.dart';
import '../../core/widgets/notice_box.dart';
import 'condition_providers.dart';

/// ② 컨디션 체크 (F-02, F-04).
class ConditionScreen extends ConsumerWidget {
  const ConditionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final areas = ref.watch(exerciseDataProvider).areas;
    final conditions = ref.watch(conditionProvider);
    final painNames = [
      for (final a in areas)
        if (conditions[a.id] == Condition.pain) a.name,
    ];

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => context.pop(),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.subText,
                    minimumSize: const Size(44, 44),
                    padding: EdgeInsets.zero,
                  ),
                  child: const Text('← 홈', style: TextStyle(fontSize: 15)),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 8),
                      const Text(
                        '오늘 몸 상태는\n어때요?',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const _Hints(),
                      const SizedBox(height: 20),
                      for (final area in areas) ...[
                        _AreaRow(area: area, selected: conditions[area.id]!),
                        const SizedBox(height: 10),
                      ],
                      if (painNames.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        NoticeBox(
                          _painText(painNames),
                          key: const Key('condition_pain_notice'),
                        ),
                      ],
                      const SizedBox(height: 12),
                      const Text(
                        AppTexts.stopIfPain,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.warn,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('condition_submit'),
                onPressed: () => context.push('/routine'),
                child: const Text('루틴 만들기'),
              ),
              const SizedBox(height: 12),
              const NotMedicalFootnote(),
            ],
          ),
        ),
      ),
    );
  }

  String _painText(List<String> names) {
    final joined = names.join(', ');
    return '$joined${topicParticle(names.last)} ${AppTexts.consult} '
        '이 부위를 쓰는 동작은 빼고 안내할게요.';
  }
}

class _Hints extends StatelessWidget {
  const _Hints();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final c in [Condition.stiff, Condition.pain])
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${c.label}  ',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                  TextSpan(text: c.hint),
                ],
              ),
              style: const TextStyle(
                fontSize: 13,
                height: 1.5,
                color: AppColors.subText,
              ),
            ),
          ),
      ],
    );
  }
}

class _AreaRow extends ConsumerWidget {
  const _AreaRow({required this.area, required this.selected});

  final Area area;
  final Condition selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        SizedBox(
          width: 56,
          child: Text(
            area.name,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ),
        for (final c in Condition.values) ...[
          if (c != Condition.ok) const SizedBox(width: 6),
          Expanded(
            child: _OptionButton(
              key: Key('condition_${area.id}_${c.name}'),
              label: c.label,
              semanticsLabel: '${area.name} ${c.label}',
              selected: selected == c,
              color: c == Condition.pain ? AppColors.warn : AppColors.accent,
              onTap: () =>
                  ref.read(conditionProvider.notifier).select(area.id, c),
            ),
          ),
        ],
      ],
    );
  }
}

class _OptionButton extends StatelessWidget {
  const _OptionButton({
    super.key,
    required this.label,
    required this.semanticsLabel,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final String semanticsLabel;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticsLabel,
      selected: selected,
      button: true,
      excludeSemantics: true,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          backgroundColor: selected ? color : Colors.white,
          foregroundColor: selected ? Colors.white : AppColors.text,
          side: BorderSide(
            color: selected ? color : AppColors.optionBorder,
            width: 1.5,
          ),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        child: Text(label),
      ),
    );
  }
}
