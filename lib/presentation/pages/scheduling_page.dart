import 'package:flutter/material.dart';
import '../../core/theme/app_text_styles.dart';

class SchedulingPage extends StatelessWidget {
  const SchedulingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Text('排班管理', style: AppTextStyles.h1),
    );
  }
}
