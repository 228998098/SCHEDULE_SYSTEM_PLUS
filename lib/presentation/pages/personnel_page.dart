import 'package:flutter/material.dart';
import '../../core/theme/app_text_styles.dart';

class PersonnelPage extends StatelessWidget {
  const PersonnelPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Text('人员管理', style: AppTextStyles.h1),
    );
  }
}
