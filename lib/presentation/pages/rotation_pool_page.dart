import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../domain/entities/rotation_pool.dart';
import '../providers/rotation_pool_provider.dart';
import '../widgets/rotation_pool_form.dart';
import '../widgets/skeleton_loader.dart';

class RotationPoolPage extends ConsumerWidget {
  const RotationPoolPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(rotationPoolListProvider);
    final notifier = ref.read(rotationPoolListProvider.notifier);

    return Padding(
      padding: const EdgeInsets.all(AppConstants.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('轮换池管理', style: AppTextStyles.h1),
              const Spacer(),
              FilledButton.icon(
                onPressed: () => _showPoolDialog(context, null, notifier),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('新建轮换池'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.textOnPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingMd),
          Expanded(
            child: state.isLoading
                ? const SkeletonList(itemCount: 3)
                : state.error != null
                    ? _errorWidget(state.error!)
                    : _buildPoolList(state, notifier),
          ),
        ],
      ),
    );
  }

  Widget _buildPoolList(RotationPoolListState state, RotationPoolListNotifier notifier) {
    if (state.pools.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.sync_alt_rounded,
                size: 48, color: AppColors.textHint.withValues(alpha: 0.4)),
            const SizedBox(height: AppConstants.spacingMd),
            Text(
              '暂无轮换池数据',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textHint),
            ),
            const SizedBox(height: AppConstants.spacingSm),
            Text(
              '创建轮换池可让特定人员按固定周期交替值班',
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.textHint),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      itemCount: state.pools.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppConstants.spacingSm),
      itemBuilder: (context, index) {
        final pool = state.pools[index];
        return _PoolListTile(
          pool: pool,
          onEdit: () => _showPoolDialog(context, pool, notifier),
          onDelete: () => _confirmDelete(context, pool, notifier),
        );
      },
    );
  }

  Widget _errorWidget(String error) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 48, color: AppColors.error),
          const SizedBox(height: AppConstants.spacingMd),
          Text(error, style: const TextStyle(color: AppColors.error)),
        ],
      ),
    );
  }

  Future<void> _showPoolDialog(
    BuildContext context,
    RotationPool? initial,
    RotationPoolListNotifier notifier,
  ) async {
    await showDialog(
      context: context,
      builder: (_) => RotationPoolForm(
        initial: initial,
        onSave: (pool) async {
          if (initial != null) {
            await notifier.update(pool);
          } else {
            await notifier.create(pool);
          }
          if (context.mounted) Navigator.of(context).pop();
        },
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    RotationPool pool,
    RotationPoolListNotifier notifier,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surfaceElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          side: const BorderSide(color: AppColors.border),
        ),
        title: const Text('确认删除', style: TextStyle(color: AppColors.textPrimary)),
        content: Text(
          '确定要删除轮换池「${pool.name}」吗？\n此操作不可撤销。',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await notifier.delete(pool.id!);
    }
  }
}

class _PoolListTile extends StatelessWidget {
  final RotationPool pool;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _PoolListTile({
    required this.pool,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        border: Border.all(
          color: pool.enabled ? AppColors.border : AppColors.borderLight,
        ),
      ),
      padding: const EdgeInsets.all(AppConstants.spacingMd),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: pool.enabled
                  ? AppColors.primaryMuted
                  : AppColors.textHint.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppConstants.radiusSm),
            ),
            child: Icon(
              Icons.sync_alt,
              color: pool.enabled ? AppColors.primary : AppColors.textHint,
              size: 20,
            ),
          ),
          const SizedBox(width: AppConstants.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      pool.name,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: pool.enabled
                            ? AppColors.textPrimary
                            : AppColors.textHint,
                      ),
                    ),
                    if (!pool.enabled) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.textHint.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          '已停用',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.textHint,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${pool.personnelIds.length}人 · 每日抽取${pool.dailyCount}人${pool.timeRanges.isNotEmpty ? ' · ${pool.timeRanges.map((r) => "${r.startTime}-${r.endTime}").join(", ")}' : ""}',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (pool.startDate != null || pool.endDate != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    '有效期: ${pool.startDate?.toIso8601String().substring(0, 10) ?? "不限"} ~ ${pool.endDate?.toIso8601String().substring(0, 10) ?? "不限"}',
                    style: const TextStyle(fontSize: 11, color: AppColors.textHint),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined, size: 18),
            color: AppColors.textSecondary,
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline, size: 18),
            color: AppColors.error,
          ),
        ],
      ),
    );
  }
}
