import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/models/area.dart';
import '../../core/models/session.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import 'history_providers.dart';

/// 지난 기록 (F-09).
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(historyProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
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
              const SizedBox(height: 8),
              const Text(
                '지난 워밍업',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: switch (history) {
                  AsyncData(:final value) when value.isEmpty => const _Message(
                    '아직 기록이 없어요.\n워밍업을 마치면 여기에 쌓여요.',
                  ),
                  AsyncData(:final value) => _HistoryList(records: value),
                  AsyncError() => _Message(
                    '기록을 불러오지 못했어요.',
                    action: OutlinedButton(
                      key: const Key('history_retry'),
                      onPressed: () => ref.invalidate(historyProvider),
                      child: const Text('다시 시도'),
                    ),
                  ),
                  _ => const _Message(
                    '기록을 불러오고 있어요.\n서버가 쉬고 있었다면 30초쯤 걸려요.',
                    action: CircularProgressIndicator(),
                  ),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text, {this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              height: 1.5,
              color: AppColors.subText,
            ),
          ),
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    );
  }
}

class _HistoryList extends ConsumerWidget {
  const _HistoryList({required this.records});

  final List<SessionRecord> records;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(exerciseDataProvider);
    String names(List<String> ids, Condition c) =>
        ids.map((id) => '${data.areaName(id)} ${c.label}').join(', ');

    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 20),
      itemCount: records.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final r = records[i];
        final conditions = [
          if (r.stiff.isNotEmpty) names(r.stiff, Condition.stiff),
          if (r.pain.isNotEmpty) names(r.pain, Condition.pain),
        ];
        return Container(
          key: Key('history_item_${r.id}'),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      formatDateTime(r.completedAt),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    formatDuration(r.totalSeconds),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      fontFeatures: tabularFigures,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                conditions.isEmpty ? '모두 괜찮아요' : conditions.join(' · '),
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: r.pain.isEmpty
                      ? AppColors.subText
                      : AppColors.warnText,
                ),
              ),
              if (r.matchTime != null) ...[
                const SizedBox(height: 2),
                Text(
                  '경기 ${formatTime(r.matchTime!)}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.subText,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
