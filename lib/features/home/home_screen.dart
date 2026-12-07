import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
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
    // 남은 시간 표시를 갱신한다.
    _clock = Timer.periodic(
      const Duration(seconds: 30),
      (_) => setState(() {}),
    );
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

  @override
  Widget build(BuildContext context) {
    final matchTime = ref.watch(matchTimeProvider);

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
                      _MatchTime(matchTime: matchTime),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        key: const Key('home_pick_time'),
                        onPressed: _pickTime,
                        child: Text(
                          matchTime == null ? '경기 시간 정하기' : '경기 시간 바꾸기',
                        ),
                      ),
                      const SizedBox(height: 40),
                      const InfoTable(
                        children: [
                          InfoRow(label: '소요 시간', value: Text('약 5분')),
                          InfoRow(
                            label: '구성',
                            value: Text('전신 8동작 + 불편 부위 보강'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('home_start'),
                onPressed: () => context.push('/condition'),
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

class _MatchTime extends StatelessWidget {
  const _MatchTime({required this.matchTime});

  final DateTime? matchTime;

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
          _remainingText(time, now),
          style: const TextStyle(fontSize: 16, height: 1.5),
        ),
      ],
    );
  }

  String _remainingText(DateTime time, DateTime now) {
    final minutes = time.difference(now).inMinutes;
    if (minutes <= 0) return '경기가 곧 시작해요.';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    final left = h == 0 ? '$m분' : (m == 0 ? '$h시간' : '$h시간 $m분');
    return '경기까지 $left 남았어요.';
  }
}
