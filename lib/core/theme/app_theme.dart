import 'package:flutter/material.dart';

/// 디자인 캔버스 "워밍업 앱 화면 디자인"의 색.
abstract final class AppColors {
  static const background = Color(0xFFF5F6F3);
  static const text = Color(0xFF14201B);
  static const subText = Color(0xFF566159);
  static const accent = Color(0xFF1E6B4F);
  static const warn = Color(0xFF7A3F00);
  static const warnBackground = Color(0xFFFBEFD9);
  static const warnText = Color(0xFF6B3A00);
  static const outline = Color(0xFFAEB8B1);
  static const optionBorder = Color(0xFFC3CBC5);
  static const divider = Color(0xFFD5DBD6);
}

/// 타이머·시간처럼 숫자가 바뀌는 곳에 쓰는 고정폭 숫자 스타일.
const tabularFigures = [FontFeature.tabularFigures()];

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.accent,
    primary: AppColors.accent,
    surface: AppColors.background,
    onSurface: AppColors.text,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    dividerColor: AppColors.divider,
    textTheme: Typography.blackMountainView.apply(
      bodyColor: AppColors.text,
      displayColor: AppColors.text,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(58),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.text,
        minimumSize: const Size(0, 44),
        side: const BorderSide(color: AppColors.outline, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
      ),
    ),
  );
}
