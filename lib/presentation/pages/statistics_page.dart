import 'package:flutter/material.dart';
import '../../core/theme/app_text_styles.dart';

class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Text('统计分析', style: AppTextStyles.h1),
    );
  }
}
