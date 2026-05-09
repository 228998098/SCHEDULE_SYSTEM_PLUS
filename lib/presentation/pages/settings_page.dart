import 'package:flutter/material.dart';
import '../../core/theme/app_text_styles.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Text('系统设置', style: AppTextStyles.h1),
    );
  }
}
