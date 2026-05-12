import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../domain/entities/post.dart';
import '../../domain/entities/enums.dart';

class PostForm extends StatefulWidget {
  final Post? initial;
  final Function(Post) onSave;

  const PostForm({super.key, this.initial, required this.onSave});

  @override
  State<PostForm> createState() => _PostFormState();
}

class _PostFormState extends State<PostForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late int _requiredPersonnel;
  late bool _isRequired;
  late PostMatchMode _matchMode;
  late ShiftConfigMode _shiftConfigMode;

  late double _scoreWeight;
  late final TextEditingController _rankRequirementsCtrl;
  late bool _requireDifferentRanks;
  late int? _shiftsPerDay;
  late int? _shiftDurationMinutes;
  late final TextEditingController _dayStartTimeCtrl;
  late List<CustomShiftSlot> _customShiftSlots;
  late List<_PositionEntry> _positions;

  bool _showAdvanced = false;

  @override
  void initState() {
    super.initState();
    final p = widget.initial;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _requiredPersonnel = p?.requiredPersonnel ?? 1;
    _isRequired = p?.isRequired ?? true;
    _matchMode = p?.matchMode ?? PostMatchMode.rank;
    _shiftConfigMode = p?.shiftConfigMode ?? ShiftConfigMode.evenDistribution;

    _scoreWeight = p?.scoreWeight ?? 1.0;
    _rankRequirementsCtrl = TextEditingController(
      text: p?.rankRequirements.join('，') ?? '',
    );
    _requireDifferentRanks = p?.requireDifferentRanks ?? false;
    _shiftsPerDay = p?.shiftsPerDay;
    _shiftDurationMinutes = p?.shiftDurationMinutes;
    _dayStartTimeCtrl = TextEditingController(text: p?.dayStartTime ?? '');
    _customShiftSlots = p != null
        ? p.customShiftSlots.map((s) => s.copyWith()).toList()
        : [];
    _positions = p != null
        ? p.positions.map((pos) => _PositionEntry.fromPosition(pos)).toList()
        : [];
    if (_shiftsPerDay == null && _shiftConfigMode == ShiftConfigMode.evenDistribution) {
      _shiftsPerDay = 3;
      _shiftDurationMinutes = 480;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _rankRequirementsCtrl.dispose();
    _dayStartTimeCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final base = widget.initial ?? Post(name: '');
    final validSlots = _customShiftSlots
        .where((s) => s.label.trim().isNotEmpty || s.startTime.trim().isNotEmpty || s.endTime.trim().isNotEmpty)
        .toList();
    final validPositions = _positions
        .where((e) => e.name.trim().isNotEmpty)
        .toList();
    try {
      final result = base.copyWith(
        name: _nameCtrl.text.trim(),
        requiredPersonnel: _requiredPersonnel,
        isRequired: _isRequired,
        matchMode: _matchMode,
        shiftConfigMode: _shiftConfigMode,
        scoreWeight: _scoreWeight,
        rankRequirements: _rankRequirementsCtrl.text
            .split(RegExp(r'[,，]'))
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList(),
        requireDifferentRanks: _requireDifferentRanks,
        shiftsPerDay: _shiftConfigMode == ShiftConfigMode.evenDistribution ? _shiftsPerDay : null,
        shiftDurationMinutes: _shiftConfigMode == ShiftConfigMode.evenDistribution ? _shiftDurationMinutes : null,
        dayStartTime: _dayStartTimeCtrl.text.trim().isNotEmpty ? _dayStartTimeCtrl.text.trim() : null,
        customShiftSlots: _shiftConfigMode == ShiftConfigMode.custom ? validSlots : [],
        positions: validPositions.map((e) => e.toPosition()).toList(),
      );
      widget.onSave(result);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存失败: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  void _addCustomSlot() {
    setState(() {
      _customShiftSlots.add(const CustomShiftSlot(
        label: '',
        startTime: '',
        endTime: '',
      ));
    });
  }

  void _removeCustomSlot(int index) {
    setState(() => _customShiftSlots.removeAt(index));
  }

  void _addPosition() {
    setState(() {
      _positions.add(_PositionEntry(
        name: '',
        requiredCount: 1,
        allowedRanksText: '',
      ));
    });
  }

  void _removePosition(int index) {
    setState(() => _positions.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildBasicSection(),
            const Divider(height: AppConstants.spacingXl, color: AppColors.border),
            _buildAdvancedToggle(),
            if (_showAdvanced) ...[
              const SizedBox(height: AppConstants.spacingMd),
              _buildAdvancedSection(),
            ],
            const Divider(height: AppConstants.spacingXl, color: AppColors.border),
            _buildShiftConfigSection(),
            const Divider(height: AppConstants.spacingXl, color: AppColors.border),
            _buildPositionsSection(),
            const SizedBox(height: AppConstants.spacingLg),
            ElevatedButton(
              onPressed: _submit,
              child: Text(widget.initial != null ? '保存修改' : '添加哨位'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        TextFormField(
          controller: _nameCtrl,
          decoration: const InputDecoration(labelText: '哨位名称'),
          validator: (v) => (v == null || v.trim().isEmpty) ? '请输入哨位名称' : null,
        ),
        const SizedBox(height: AppConstants.spacingMd),
        _buildLabeledSlider(
          label: '所需人数',
          value: _requiredPersonnel.toDouble(),
          displayValue: '$_requiredPersonnel',
          min: 1,
          max: 10,
          divisions: 9,
          onChanged: (v) => setState(() => _requiredPersonnel = v.round()),
        ),
        const SizedBox(height: AppConstants.spacingSm),
        DropdownButtonFormField<PostMatchMode>(
          initialValue: _matchMode,
          decoration: const InputDecoration(labelText: '匹配模式'),
          items: PostMatchMode.values.map((m) {
            return DropdownMenuItem(value: m, child: Text(m.label));
          }).toList(),
          onChanged: (v) {
            if (v != null) setState(() => _matchMode = v);
          },
        ),
        const SizedBox(height: AppConstants.spacingMd),
        DropdownButtonFormField<ShiftConfigMode>(
          initialValue: _shiftConfigMode,
          decoration: const InputDecoration(labelText: '轮班模式'),
          items: ShiftConfigMode.values.map((m) {
            return DropdownMenuItem(value: m, child: Text(m.label));
          }).toList(),
          onChanged: (v) {
            if (v != null) setState(() => _shiftConfigMode = v);
          },
        ),
        const SizedBox(height: AppConstants.spacingMd),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('必设哨位', style: AppTextStyles.bodyMedium),
          subtitle: Text(
            '必设哨位在排班时必须优先安排人员',
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textHint),
          ),
          value: _isRequired,
          activeThumbColor: AppColors.primary,
          onChanged: (v) => setState(() => _isRequired = v),
        ),
      ],
    );
  }

  Widget _buildAdvancedToggle() {
    return InkWell(
      onTap: () => setState(() => _showAdvanced = !_showAdvanced),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingSm),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _showAdvanced ? Icons.expand_less : Icons.expand_more,
              size: 20,
              color: AppColors.primary,
            ),
            const SizedBox(width: AppConstants.spacingXs),
            Text(
              '高级配置',
              style: AppTextStyles.labelLarge.copyWith(color: AppColors.primary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdvancedSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildLabeledSlider(
          label: '公平性权重',
          value: _scoreWeight,
          displayValue: _scoreWeight.toStringAsFixed(1),
          min: 0.5,
          max: 3.0,
          divisions: 25,
          onChanged: (v) => setState(() => _scoreWeight = v),
        ),
        Text(
          '权重越高，排班时越优先优待该哨位人员',
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textHint),
        ),
        const SizedBox(height: AppConstants.spacingMd),
        TextFormField(
          controller: _rankRequirementsCtrl,
          decoration: const InputDecoration(
            labelText: '军衔要求',
            hintText: '用逗号分隔，如：上等兵,下士,中士',
          ),
        ),
        Text(
          '留空表示不限制军衔',
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textHint),
        ),
        const SizedBox(height: AppConstants.spacingMd),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('要求不同军衔', style: AppTextStyles.bodyMedium),
          subtitle: Text(
            '哨位内各岗位须由不同军衔人员担任',
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textHint),
          ),
          value: _requireDifferentRanks,
          activeThumbColor: AppColors.primary,
          onChanged: (v) => setState(() => _requireDifferentRanks = v),
        ),
        const SizedBox(height: AppConstants.spacingMd),
        TextFormField(
          controller: _dayStartTimeCtrl,
          decoration: const InputDecoration(
            labelText: '执勤开始时间',
            hintText: 'HH:mm 如 06:00',
          ),
          keyboardType: TextInputType.datetime,
        ),
        Text(
          '留空使用默认时间（00:00）',
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textHint),
        ),
      ],
    );
  }

  Widget _buildShiftConfigSection() {
    if (_shiftConfigMode == ShiftConfigMode.evenDistribution) {
      return _buildEvenDistributionFields();
    }
    if (_shiftConfigMode == ShiftConfigMode.custom) {
      return _buildCustomShiftSlotsSection();
    }
    return const SizedBox.shrink();
  }

  Widget _buildEvenDistributionFields() {
    final shifts = _shiftsPerDay ?? 3;
    final durationMinutes = _shiftDurationMinutes ?? 480;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildLabeledSlider(
          label: '每日班次数',
          value: shifts.toDouble(),
          displayValue: '$shifts',
          min: 1,
          max: 6,
          divisions: 5,
          onChanged: (v) => setState(() => _shiftsPerDay = v.round()),
        ),
        const SizedBox(height: AppConstants.spacingMd),
        DropdownButtonFormField<int>(
          initialValue: durationMinutes,
          decoration: const InputDecoration(labelText: '班次时长'),
          items: const [
            DropdownMenuItem(value: 120, child: Text('2 小时')),
            DropdownMenuItem(value: 240, child: Text('4 小时')),
            DropdownMenuItem(value: 360, child: Text('6 小时')),
            DropdownMenuItem(value: 480, child: Text('8 小时')),
          ],
          onChanged: (v) {
            if (v != null) setState(() => _shiftDurationMinutes = v);
          },
        ),
        const SizedBox(height: AppConstants.spacingSm),
        Text(
          '计算：$shifts班 × ${durationMinutes ~/ 60}小时/班 = ${shifts * durationMinutes ~/ 60}小时执勤',
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.primary),
        ),
      ],
    );
  }

  Widget _buildCustomShiftSlotsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Text('自定义班次', style: AppTextStyles.labelLarge),
            const Spacer(),
            TextButton.icon(
              onPressed: _addCustomSlot,
              icon: const Icon(Icons.add, size: 16),
              label: const Text('添加班次'),
            ),
          ],
        ),
        if (_customShiftSlots.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingMd),
            child: Text(
              '暂无自定义班次，请点击"添加班次"',
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.textHint),
            ),
          ),
        ..._customShiftSlots.asMap().entries.map((entry) {
          final index = entry.key;
          return _CustomSlotCard(
            slot: entry.value,
            onChanged: (updated) => setState(() => _customShiftSlots[index] = updated),
            onRemove: () => _removeCustomSlot(index),
          );
        }),
      ],
    );
  }

  Widget _buildPositionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Text('岗位配置', style: AppTextStyles.labelLarge),
            Text(
              '（可选）',
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.textHint),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: _addPosition,
              icon: const Icon(Icons.add, size: 16),
              label: const Text('添加岗位'),
            ),
          ],
        ),
        if (_positions.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingMd),
            child: Text(
              '暂无岗位配置。岗位用于细化哨位内不同职责的人员分配',
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.textHint),
            ),
          ),
        ..._positions.asMap().entries.map((entry) {
          final index = entry.key;
          return _PositionCard(
            entry: entry.value,
            index: index,
            onChanged: (updated) => setState(() => _positions[index] = updated),
            onRemove: () => _removePosition(index),
          );
        }),
      ],
    );
  }

  Widget _buildLabeledSlider({
    required String label,
    required double value,
    required String displayValue,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label: $displayValue',
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          activeColor: AppColors.primary,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _PositionEntry {
  String name;
  int requiredCount;
  String allowedRanksText;
  final int tempId;
  static int _nextId = -1;

  _PositionEntry({
    required this.name,
    required this.requiredCount,
    required this.allowedRanksText,
  }) : tempId = _nextId--;

  _PositionEntry.fromPosition(Position p)
      : name = p.name,
        requiredCount = p.requiredCount,
        allowedRanksText = p.allowedRanks.join('，'),
        tempId = p.id;

  Position toPosition() => Position(
        id: tempId,
        name: name,
        requiredCount: requiredCount,
        allowedRanks: allowedRanksText
            .split(RegExp(r'[,，]'))
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList(),
      );
}

class _CustomSlotCard extends StatelessWidget {
  final CustomShiftSlot slot;
  final ValueChanged<CustomShiftSlot> onChanged;
  final VoidCallback onRemove;

  const _CustomSlotCard({
    required this.slot,
    required this.onChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingSm),
      padding: const EdgeInsets.all(AppConstants.spacingMd),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: slot.label.isEmpty ? null : slot.label,
                  decoration: const InputDecoration(
                    labelText: '班次名称',
                    hintText: '如：早班',
                    isDense: true,
                  ),
                  onChanged: (v) => onChanged(slot.copyWith(label: v)),
                ),
              ),
              const SizedBox(width: AppConstants.spacingSm),
              IconButton(
                icon: const Icon(Icons.remove_circle_outline, size: 18),
                onPressed: onRemove,
                color: AppColors.error.withValues(alpha: 0.7),
                tooltip: '删除班次',
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingSm),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: slot.startTime.isEmpty ? null : slot.startTime,
                  decoration: const InputDecoration(
                    labelText: '开始时间',
                    hintText: 'HH:mm',
                    isDense: true,
                  ),
                  keyboardType: TextInputType.datetime,
                  onChanged: (v) => onChanged(slot.copyWith(startTime: v)),
                ),
              ),
              const SizedBox(width: AppConstants.spacingMd),
              Expanded(
                child: TextFormField(
                  initialValue: slot.endTime.isEmpty ? null : slot.endTime,
                  decoration: const InputDecoration(
                    labelText: '结束时间',
                    hintText: 'HH:mm',
                    isDense: true,
                  ),
                  keyboardType: TextInputType.datetime,
                  onChanged: (v) => onChanged(slot.copyWith(endTime: v)),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingSm),
          Row(
            children: [
              Text('所需人数:', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
              const SizedBox(width: AppConstants.spacingSm),
              DropdownButton<int>(
                value: slot.requiredPersonnel,
                items: List.generate(5, (i) => i + 1)
                    .map((n) => DropdownMenuItem(value: n, child: Text('$n')))
                    .toList(),
                onChanged: (v) {
                  if (v != null) onChanged(slot.copyWith(requiredPersonnel: v));
                },
                underline: const SizedBox.shrink(),
                style: AppTextStyles.bodyMedium,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PositionCard extends StatelessWidget {
  final _PositionEntry entry;
  final int index;
  final ValueChanged<_PositionEntry> onChanged;
  final VoidCallback onRemove;

  const _PositionCard({
    required this.entry,
    required this.index,
    required this.onChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingSm),
      padding: const EdgeInsets.all(AppConstants.spacingMd),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${index + 1}',
                  style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary),
                ),
              ),
              const SizedBox(width: AppConstants.spacingSm),
              Expanded(
                child: TextFormField(
                  initialValue: entry.name.isEmpty ? null : entry.name,
                  decoration: const InputDecoration(
                    labelText: '岗位名称',
                    hintText: '如：哨长',
                    isDense: true,
                  ),
                  onChanged: (v) => onChanged(_PositionEntry(
                    name: v,
                    requiredCount: entry.requiredCount,
                    allowedRanksText: entry.allowedRanksText,
                  )),
                ),
              ),
              const SizedBox(width: AppConstants.spacingSm),
              IconButton(
                icon: const Icon(Icons.remove_circle_outline, size: 18),
                onPressed: onRemove,
                color: AppColors.error.withValues(alpha: 0.7),
                tooltip: '删除岗位',
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingSm),
          Row(
            children: [
              Text('所需人数:', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
              const SizedBox(width: AppConstants.spacingSm),
              DropdownButton<int>(
                value: entry.requiredCount,
                items: List.generate(5, (i) => i + 1)
                    .map((n) => DropdownMenuItem(value: n, child: Text('$n')))
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    onChanged(_PositionEntry(
                      name: entry.name,
                      requiredCount: v,
                      allowedRanksText: entry.allowedRanksText,
                    ));
                  }
                },
                underline: const SizedBox.shrink(),
                style: AppTextStyles.bodyMedium,
              ),
              const SizedBox(width: AppConstants.spacingLg),
              Expanded(
                child: TextFormField(
                  initialValue: entry.allowedRanksText.isEmpty ? null : entry.allowedRanksText,
                  decoration: const InputDecoration(
                    labelText: '允许军衔',
                    hintText: '逗号分隔，留空不限制',
                    isDense: true,
                  ),
                  onChanged: (v) => onChanged(_PositionEntry(
                    name: entry.name,
                    requiredCount: entry.requiredCount,
                    allowedRanksText: v,
                  )),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
