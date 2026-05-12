import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/military_ranks.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../domain/entities/personnel.dart';
import '../../domain/entities/enums.dart';
import '../providers/personnel_provider.dart';
import '../providers/posts_provider.dart';
import '../widgets/personnel_form.dart';
import '../widgets/skeleton_loader.dart';

class PersonnelPage extends ConsumerStatefulWidget {
  const PersonnelPage({super.key});

  @override
  ConsumerState<PersonnelPage> createState() => _PersonnelPageState();
}

class _PersonnelPageState extends ConsumerState<PersonnelPage> {
  final Set<int> _selectedIds = {};

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(personnelListProvider);
    final notifier = ref.read(personnelListProvider.notifier);

    return Padding(
      padding: const EdgeInsets.all(AppConstants.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('人员管理', style: AppTextStyles.h1),
              const Spacer(),
              FilledButton.icon(
                onPressed: () => _showPersonnelDialog(null, notifier),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('添加人员'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.textOnPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingMd),
          _buildToolbar(state, notifier),
          const SizedBox(height: AppConstants.spacingMd),
          Expanded(
            child: state.isLoading
                ? const SkeletonList(itemCount: 6)
                : state.error != null
                    ? _errorWidget(state.error!)
                    : _buildPersonnelList(state, notifier),
          ),
        ],
      ),
    );
  }

  Widget _buildToolbar(PersonnelListState state, PersonnelListNotifier notifier) {
    if (_selectedIds.isNotEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.primaryMuted.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Icon(Icons.check_circle, color: AppColors.primary, size: 18),
            const SizedBox(width: 8),
            Text(
              '已选择 ${_selectedIds.length} 人',
              style: AppTextStyles.labelLarge.copyWith(color: AppColors.primary),
            ),
            const SizedBox(width: 16),
            TextButton.icon(
              onPressed: () => setState(() => _selectedIds.clear()),
              icon: const Icon(Icons.close, size: 16),
              label: const Text('取消'),
            ),
            const Spacer(),
            _buildBatchActionButton(
              icon: Icons.edit_note,
              label: '修改状态',
              onPressed: () => _showBatchStatusDialog(notifier),
              color: AppColors.primary,
            ),
            const SizedBox(width: 8),
            _buildBatchActionButton(
              icon: Icons.military_tech,
              label: '修改军衔',
              onPressed: () => _showBatchRankDialog(notifier),
              color: AppColors.primary,
            ),
            const SizedBox(width: 8),
            _buildBatchActionButton(
              icon: Icons.delete,
              label: '批量删除',
              onPressed: () => _confirmBatchDelete(notifier),
              color: AppColors.error,
            ),
          ],
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          flex: 3,
          child: TextField(
            decoration: InputDecoration(
              hintText: '搜索姓名、军衔...',
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              suffixIcon: state.searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () => notifier.setSearch(''),
                    )
                  : null,
              isDense: true,
            ),
            onChanged: notifier.setSearch,
          ),
        ),
        const SizedBox(width: AppConstants.spacingMd),
        SizedBox(
          width: 120,
          child: DropdownButtonFormField<PersonnelStatus?>(
            initialValue: state.filterStatus,
            decoration: const InputDecoration(labelText: '状态', isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
            items: [
              const DropdownMenuItem(value: null, child: Text('全部', style: TextStyle(fontSize: 13))),
              ...PersonnelStatus.values.map((s) => DropdownMenuItem(value: s, child: Text(s.label, style: const TextStyle(fontSize: 13)))),
            ],
            onChanged: (v) => notifier.setStatusFilter(v),
          ),
        ),
        const SizedBox(width: AppConstants.spacingSm),
        SizedBox(
          width: 130,
          child: DropdownButtonFormField<String?>(
            initialValue: state.filterRank,
            decoration: const InputDecoration(labelText: '军衔', isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
            items: [
              const DropdownMenuItem(value: null, child: Text('全部', style: TextStyle(fontSize: 13))),
              ...militaryRanks.map((r) => DropdownMenuItem(value: r, child: Text(r, style: const TextStyle(fontSize: 13)))),
            ],
            onChanged: (v) => notifier.setRankFilter(v),
          ),
        ),
        if (state.filterStatus != null || state.filterRank != null) ...[
          const SizedBox(width: AppConstants.spacingSm),
          IconButton(
            icon: const Icon(Icons.clear_rounded, size: 18),
            tooltip: '清除筛选',
            onPressed: notifier.clearFilters,
          ),
        ],
      ],
    );
  }

  Widget _buildBatchActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required Color color,
  }) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 16, color: color),
      label: Text(label, style: TextStyle(color: color, fontSize: 13)),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12),
      ),
    );
  }

  Widget _buildPersonnelList(PersonnelListState state, PersonnelListNotifier notifier) {
    final personnel = state.personnel;

    if (personnel.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.person_off_rounded, size: 48, color: AppColors.textHint.withValues(alpha: 0.4)),
            const SizedBox(height: AppConstants.spacingMd),
            Text('暂无人员数据', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textHint)),
          ],
        ),
      );
    }

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(AppConstants.radiusMd)),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 40,
                child: Checkbox(
                  value: _selectedIds.length == personnel.length && personnel.isNotEmpty,
                  tristate: _selectedIds.isNotEmpty && _selectedIds.length < personnel.length,
                  activeColor: AppColors.primary,
                  onChanged: (v) {
                    setState(() {
                      if (v == true || v == null) {
                        _selectedIds.addAll(personnel.map((p) => p.id!));
                      } else {
                        _selectedIds.clear();
                      }
                    });
                  },
                ),
              ),
              const Expanded(flex: 2, child: Text('姓名', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
              const Expanded(flex: 2, child: Text('状态', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
              const Expanded(flex: 2, child: Text('军衔', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
              const Expanded(flex: 2, child: Text('班排', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
              const Expanded(flex: 3, child: Text('岗位', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
              SizedBox(
                width: 90,
                child: Text('共 ${personnel.length} 人', style: const TextStyle(color: Colors.grey, fontSize: 11)),
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: AppColors.border),
                right: BorderSide(color: AppColors.border),
                bottom: BorderSide(color: AppColors.border),
              ),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(AppConstants.radiusMd)),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(AppConstants.radiusMd)),
              child: ListView.separated(
                padding: EdgeInsets.zero,
                itemCount: personnel.length,
                separatorBuilder: (_, i) => Divider(height: 1, color: AppColors.border.withValues(alpha: 0.5)),
                itemBuilder: (context, index) {
                  final p = personnel[index];
                  return _buildPersonnelRow(p, notifier, index);
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPersonnelRow(Personnel p, PersonnelListNotifier notifier, int index) {
    final isSelected = p.id != null && _selectedIds.contains(p.id);
    final bgColor = isSelected
        ? AppColors.primaryMuted.withValues(alpha: 0.3)
        : (index % 2 == 0 ? AppColors.surface : AppColors.surface.withValues(alpha: 0.5));

    return InkWell(
      onTap: () => _showPersonnelDialog(p, notifier),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        color: bgColor,
        child: Row(
          children: [
            SizedBox(
              width: 40,
              child: Checkbox(
                value: isSelected,
                activeColor: AppColors.primary,
                onChanged: (v) {
                  setState(() {
                    if (v == true && p.id != null) {
                      _selectedIds.add(p.id!);
                    } else {
                      _selectedIds.remove(p.id);
                    }
                  });
                },
              ),
            ),
            Expanded(
              flex: 2,
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.primaryMuted,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      p.name.isNotEmpty ? p.name[0] : '?',
                      style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.name, style: AppTextStyles.labelLarge),
                        if (p.isNewRecruit)
                          Text('新兵', style: AppTextStyles.labelSmall.copyWith(color: AppColors.accent, fontSize: 9)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: _statusColor(p.status).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  p.status.label,
                  style: AppTextStyles.labelSmall.copyWith(color: _statusColor(p.status), fontSize: 11),
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(p.rank, style: AppTextStyles.bodySmall),
            ),
            Expanded(
              flex: 2,
              child: Text('${p.squad}/${p.platoon}', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
            ),
            Expanded(
              flex: 3,
              child: p.dutyRoles.isEmpty
                  ? Text('未限制', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textHint))
                  : Wrap(
                      spacing: 4,
                      runSpacing: 2,
                      children: p.dutyRoles.map((r) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: AppColors.primaryMuted.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: Text(r, style: const TextStyle(fontSize: 10, color: Color(0xFF7B8CDE))),
                      )).toList(),
                    ),
            ),
            SizedBox(
              width: 90,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (p.fixedShiftPeriods.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: Icon(Icons.schedule, size: 14, color: AppColors.primary.withValues(alpha: 0.6)),
                    ),
                  IconButton(
                    icon: const Icon(Icons.edit_rounded, size: 16),
                    onPressed: () => _showPersonnelDialog(p, notifier),
                    color: AppColors.textSecondary,
                    tooltip: '编辑',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, size: 16),
                    onPressed: () => _confirmDelete(p, notifier),
                    color: AppColors.error.withValues(alpha: 0.7),
                    tooltip: '删除',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(PersonnelStatus status) {
    switch (status) {
      case PersonnelStatus.active:
        return AppColors.success;
      case PersonnelStatus.vacation:
        return Colors.orange;
      case PersonnelStatus.leave:
        return AppColors.error;
      case PersonnelStatus.out:
        return AppColors.info;
      case PersonnelStatus.rotationalRest:
        return Colors.deepPurple;
      case PersonnelStatus.training:
        return AppColors.primary;
      case PersonnelStatus.companyDutyOfficer:
        return Colors.purple;
      case PersonnelStatus.custom:
        return Colors.teal;
    }
  }

  void _showPersonnelDialog(Personnel? personnel, PersonnelListNotifier notifier) {
    final availableRoles = ref.read(availableDutyRolesProvider).valueOrNull ?? [];
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520, maxHeight: 700),
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.spacingLg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(personnel != null ? '编辑人员' : '添加人员', style: AppTextStyles.h3),
                const SizedBox(height: AppConstants.spacingLg),
                Flexible(
                  child: PersonnelForm(
                    initial: personnel,
                    availableDutyRoles: availableRoles,
                    onSave: (p) {
                      if (personnel != null) {
                        notifier.update(p);
                      } else {
                        notifier.create(p);
                      }
                      Navigator.of(ctx).pop();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _confirmDelete(Personnel p, PersonnelListNotifier notifier) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除人员「${p.name}」吗？此操作不可恢复。'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('取消')),
          ElevatedButton(
            onPressed: () {
              if (p.id != null) notifier.delete(p.id!);
              _selectedIds.remove(p.id);
              Navigator.of(ctx).pop();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: Colors.white),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }

  void _confirmBatchDelete(PersonnelListNotifier notifier) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('确认批量删除'),
        content: Text('确定要删除选中的 ${_selectedIds.length} 名人员吗？此操作不可恢复。'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('取消')),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await notifier.batchDelete(_selectedIds.toList());
              setState(() => _selectedIds.clear());
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('已删除 ${_selectedIds.length} 名人员')),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: Colors.white),
            child: const Text('批量删除'),
          ),
        ],
      ),
    );
  }

  void _showBatchStatusDialog(PersonnelListNotifier notifier) {
    PersonnelStatus selectedStatus = PersonnelStatus.active;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('批量修改状态'),
          content: DropdownButtonFormField<PersonnelStatus>(
            initialValue: selectedStatus,
            decoration: const InputDecoration(labelText: '选择新状态'),
            items: PersonnelStatus.values.map((s) => DropdownMenuItem(value: s, child: Text(s.label))).toList(),
            onChanged: (v) { if (v != null) setDialogState(() => selectedStatus = v); },
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
            FilledButton(
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                Navigator.pop(ctx);
                await notifier.batchUpdateStatus(_selectedIds.toList(), selectedStatus);
                if (mounted) {
                  messenger.showSnackBar(
                    SnackBar(content: Text('已修改 ${_selectedIds.length} 名人员的状态')),
                  );
                }
                setState(() => _selectedIds.clear());
              },
              child: const Text('确认修改'),
            ),
          ],
        ),
      ),
    );
  }

  void _showBatchRankDialog(PersonnelListNotifier notifier) {
    String selectedRank = militaryRanks.first;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('批量修改军衔'),
          content: DropdownButtonFormField<String>(
            initialValue: selectedRank,
            decoration: const InputDecoration(labelText: '选择新军衔'),
            items: militaryRanks.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
            onChanged: (v) { if (v != null) setDialogState(() => selectedRank = v); },
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
            FilledButton(
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                Navigator.pop(ctx);
                await notifier.batchUpdateRank(_selectedIds.toList(), selectedRank);
                if (mounted) {
                  messenger.showSnackBar(
                    SnackBar(content: Text('已修改 ${_selectedIds.length} 名人员的军衔')),
                  );
                }
                setState(() => _selectedIds.clear());
              },
              child: const Text('确认修改'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _errorWidget(String error) {
    return Center(
      child: Text(error, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.error)),
    );
  }
}
