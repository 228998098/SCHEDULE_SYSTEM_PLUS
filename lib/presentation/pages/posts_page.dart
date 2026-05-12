import 'package:flutter/material.dart';
import '../../core/theme/app_text_styles.dart';

class PostsPage extends StatelessWidget {
  const PostsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Text('哨位管理', style: AppTextStyles.h1),
    );
  }
}
