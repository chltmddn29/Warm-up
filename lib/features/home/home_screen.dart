import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/footnote.dart';
import '../../core/widgets/info_row.dart';
import 'home_providers.dart';

/// ① 홈: 경기 시간 (F-01).
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    // 무료 서버가 잠들어 있으면 워밍업을 마칠 즈음 기록 저장이 늦어지므로 미리 깨운다.
    unawaited(ref.read(apiProvider).wake());
    // 남은 시간 표시를 갱신한다. 분이 바뀌는 순간을 놓치지 않게 자주 다시 그린다.
    _clock = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final current = ref.read(matchTimeProvider);
    final picked = await showTimePicker(
      context: context,
      initialTime: current != null
          ? TimeOfDay.fromDateTime(current)
          : TimeOfDay.fromDateTime(
              DateTime.now().add(const Duration(hours: 1)),
            ),
      helpText: '경기 시작 시간',
    );
    if (picked != null) ref.read(matchTimeProvider.notifier).setTime(picked);
  }

  void _start() {
    if (ref.read(matchTimeProvider) == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('경기 시간을 선택해 주세요.')),
        );
      return;
    }
    context.push('/condition');
  }

  Future<void> _toggleAlarm(bool enabled) async {
    final result = await ref
        .read(alarmEnabledProvider.notifier)
        .setEnabled(enabled);
    final message = switch (result) {
      AlarmResult.needMatchTime => '경기 시간을 먼저 정해 주세요.',
      AlarmResult.tooLate => '경기 10분 전이 이미 지났어요.',
      AlarmResult.permissionDenied => '알림 권한이 없어 알림을 보낼 수 없어요.',
      AlarmResult.failed => '알림을 예약하지 못했어요.',
      AlarmResult.scheduled || AlarmResult.turnedOff => null,
    };
    if (message != null && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final matchTime = ref.watch(matchTimeProvider);
    final alarmEnabled = ref.watch(alarmEnabledProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _Header(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(top: 56),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _MatchTime(
                        matchTime: matchTime,
                        alarmEnabled: alarmEnabled,
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        key: const Key('home_pick_time'),
                        onPressed: _pickTime,
                        child: Text(
                          matchTime == null ? '경기 시간 정하기' : '경기 시간 바꾸기',
                        ),
                      ),
                      const SizedBox(height: 40),
                      InfoTable(
                        children: [
                          _AlarmRow(
                            enabled: alarmEnabled,
                            onChanged: _toggleAlarm,
                          ),
                          const InfoRow(label: '소요 시간', value: Text('약 5분')),
                          const InfoRow(
                            label: '구성',
                            value: Text('전신 8동작 + 불편 부위 보강'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        key: const Key('home_history'),
                        onPressed: () => context.push('/history'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.text,
                          minimumSize: const Size(44, 44),
                          padding: EdgeInsets.zero,
                        ),
                        child: const Text(
                          '지난 워밍업 기록 보기 →',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('home_start'),
                onPressed: _start,
                child: const Text('워밍업 시작'),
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

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '워밍업',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        Text(
          '경기 전 준비 루틴',
          style: TextStyle(fontSize: 14, color: AppColors.subText),
        ),
      ],
    );
  }
}

class _AlarmRow extends StatelessWidget {
  const _AlarmRow({required this.enabled, required this.onChanged});

  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    // 줄 어디를 눌러도 켜고 끌 수 있게 한다.
    return MergeSemantics(
      child: InkWell(
        key: const Key('home_alarm'),
        onTap: () => onChanged(!enabled),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.divider)),
          ),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  '10분 전 알림',
                  style: TextStyle(fontSize: 15, color: AppColors.subText),
                ),
              ),
              Text(
                enabled ? '켜짐' : '꺼짐',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 10),
              Switch(
                key: const Key('home_alarm_switch'),
                value: enabled,
                onChanged: onChanged,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MatchTime extends StatelessWidget {
  const _MatchTime({required this.matchTime, required this.alarmEnabled});

  final DateTime? matchTime;
  final bool alarmEnabled;

  @override
  Widget build(BuildContext context) {
    final time = matchTime;
    if (time == null) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '오늘 경기 시작',
            style: TextStyle(fontSize: 15, color: AppColors.subText),
          ),
          SizedBox(height: 8),
          Text(
            '경기 시간을\n정해 주세요',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
          SizedBox(height: 8),
          Text(
            '경기 10분 전에 워밍업을 시작하면 좋아요.',
            style: TextStyle(fontSize: 16, height: 1.5),
          ),
        ],
      );
    }

    final now = DateTime.now();
    final isToday = time.day == now.day;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isToday ? '오늘 경기 시작' : '내일 경기 시작',
          style: const TextStyle(fontSize: 15, color: AppColors.subText),
        ),
        const SizedBox(height: 8),
        Text(
          formatTime(time),
          key: const Key('home_match_time'),
          style: const TextStyle(
            fontSize: 84,
            fontWeight: FontWeight.w700,
            height: 1,
            letterSpacing: -2,
            fontFeatures: tabularFigures,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          formatRemaining(time, now),
          style: const TextStyle(fontSize: 16, height: 1.5),
        ),
        if (alarmEnabled)
          Text(
            '경기 10분 전인 ${formatTime(time.subtract(alarmLeadTime))}에 알림으로 알려드려요.',
            key: const Key('home_alarm_text'),
            style: const TextStyle(fontSize: 16, height: 1.5),
          ),
      ],
    );
  }
}
