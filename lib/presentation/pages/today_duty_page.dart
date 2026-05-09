import 'package:flutter/material.dart';
import '../../core/theme/app_text_styles.dart';

class TodayDutyPage extends StatelessWidget {
  const TodayDutyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Text('今日值班', style: AppTextStyles.h1),
    );
  }
}
