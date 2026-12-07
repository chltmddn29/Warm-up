import 'package:flutter/material.dart';

import '../constants/texts.dart';
import '../theme/app_theme.dart';

/// 화면 하단의 "의료 조언이 아니에요" 문구.
class NotMedicalFootnote extends StatelessWidget {
  const NotMedicalFootnote({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text(
      AppTexts.notMedical,
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 13, height: 1.5, color: AppColors.subText),
    );
  }
}
