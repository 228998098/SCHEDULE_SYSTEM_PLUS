import 'package:flutter/material.dart';
import '../../core/theme/app_text_styles.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Text('仪表盘', style: AppTextStyles.h1),
    );
  }
}
