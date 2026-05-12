import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/entities/rotation_pool.dart';

class RotationPoolForm extends StatefulWidget {
  final RotationPool? initial;
  final Function(RotationPool) onSave;

  const RotationPoolForm({super.key, this.initial, required this.onSave});

  @override
  State<RotationPoolForm> createState() => _RotationPoolFormState();
}

class _RotationPoolFormState extends State<RotationPoolForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _personnelIdsCtrl;
  late final TextEditingController _dailyCountCtrl;
  late List<_TimeRangeEntry> _timeRanges;
  late bool _enabled;
  late final TextEditingController _startDateCtrl;
  late final TextEditingController _endDateCtrl;

  @override
  void initState() {
    super.initState();
    final pool = widget.initial;
    _nameCtrl = TextEditingController(text: pool?.name ?? '');
    _personnelIdsCtrl = TextEditingController(
      text: pool?.personnelIds.join(', ') ?? '',
    );
    _dailyCountCtrl = TextEditingController(
      text: (pool?.dailyCount ?? 1).toString(),
    );
    _timeRanges = pool?.timeRanges
            .map((r) => _TimeRangeEntry(
                  startCtrl: TextEditingController(text: r.startTime),
                  endCtrl: TextEditingController(text: r.endTime),
                ))
            .toList() ??
        [];
    _enabled = pool?.enabled ?? true;
    _startDateCtrl = TextEditingController(
      text: pool?.startDate?.toIso8601String().substring(0, 10) ?? '',
    );
    _endDateCtrl = TextEditingController(
      text: pool?.endDate?.toIso8601String().substring(0, 10) ?? '',
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _personnelIdsCtrl.dispose();
    _dailyCountCtrl.dispose();
    _startDateCtrl.dispose();
    _endDateCtrl.dispose();
    for (final entry in _timeRanges) {
      entry.startCtrl.dispose();
      entry.endCtrl.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final personnelIds = _personnelIdsCtrl.text
        .split(RegExp(r'[,，\s]+'))
        .where((s) => int.tryParse(s.trim()) != null)
        .map(int.parse)
        .toList();

    final timeRanges = _timeRanges
        .where((e) => e.startCtrl.text.trim().isNotEmpty && e.endCtrl.text.trim().isNotEmpty)
        .map((e) => PoolTimeRange(
              startTime: e.startCtrl.text.trim(),
              endTime: e.endCtrl.text.trim(),
            ))
        .toList();

    final pool = RotationPool(
      id: widget.initial?.id,
      name: _nameCtrl.text.trim(),
      personnelIds: personnelIds,
      dailyCount: int.tryParse(_dailyCountCtrl.text.trim()) ?? 1,
      timeRanges: timeRanges,
      enabled: _enabled,
      startDate: _startDateCtrl.text.trim().isNotEmpty
          ? DateTime.tryParse(_startDateCtrl.text.trim())
          : null,
      endDate: _endDateCtrl.text.trim().isNotEmpty
          ? DateTime.tryParse(_endDateCtrl.text.trim())
          : null,
      createdAt: widget.initial?.createdAt,
      updatedAt: DateTime.now(),
    );

    widget.onSave(pool);
  }

  void _addTimeRange() {
    setState(() {
      _timeRanges.add(_TimeRangeEntry(
        startCtrl: TextEditingController(text: '18:00'),
        endCtrl: TextEditingController(text: '02:00'),
      ));
    });
  }

  void _removeTimeRange(int index) {
    setState(() {
      _timeRanges[index].startCtrl.dispose();
      _timeRanges[index].endCtrl.dispose();
      _timeRanges.removeAt(index);
    });
  }

  Future<void> _pickDate(TextEditingController ctrl) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.primary,
              onPrimary: AppColors.textOnPrimary,
              surface: AppColors.surfaceElevated,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      ctrl.text = picked.toIso8601String().substring(0, 10);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surfaceElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        side: const BorderSide(color: AppColors.border, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingLg),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.initial == null ? '新建轮换池' : '编辑轮换池',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppConstants.spacingMd),
                _textField(label: '名称', ctrl: _nameCtrl, hintText: '如: 夜班轮换池'),
                const SizedBox(height: AppConstants.spacingSm),
                _textField(
                  label: '人员ID列表',
                  ctrl: _personnelIdsCtrl,
                  hintText: '用逗号分隔，如: 1, 2, 3',
                ),
                const SizedBox(height: AppConstants.spacingSm),
                _textField(
                  label: '每日抽取人数',
                  ctrl: _dailyCountCtrl,
                  hintText: '1',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: AppConstants.spacingMd),
                Row(
                  children: [
                    const Text(
                      '时间段',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: _addTimeRange,
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('添加'),
                    ),
                  ],
                ),
                ...List.generate(_timeRanges.length, (i) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppConstants.spacingSm),
                    child: Row(
                      children: [
                        Expanded(
                          child: _textField(
                            label: '开始',
                            ctrl: _timeRanges[i].startCtrl,
                            hintText: '18:00',
                          ),
                        ),
                        const SizedBox(width: AppConstants.spacingSm),
                        Expanded(
                          child: _textField(
                            label: '结束',
                            ctrl: _timeRanges[i].endCtrl,
                            hintText: '02:00',
                          ),
                        ),
                        IconButton(
                          onPressed: () => _removeTimeRange(i),
                          icon: const Icon(Icons.remove_circle_outline, size: 18),
                          color: AppColors.error,
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: AppConstants.spacingSm),
                Row(
                  children: [
                    Text('启用', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                    const Spacer(),
                    Switch(
                      value: _enabled,
                      onChanged: (v) => setState(() => _enabled = v),
                      activeTrackColor: AppColors.primary,
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.spacingSm),
                Row(
                  children: [
                    Expanded(
                      child: _dateField(label: '开始日期', ctrl: _startDateCtrl),
                    ),
                    const SizedBox(width: AppConstants.spacingSm),
                    Expanded(
                      child: _dateField(label: '结束日期', ctrl: _endDateCtrl),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.spacingLg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('取消'),
                    ),
                    const SizedBox(width: AppConstants.spacingSm),
                    FilledButton(
                      onPressed: _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.textOnPrimary,
                      ),
                      child: const Text('保存'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _textField({
    required String label,
    required TextEditingController ctrl,
    String? hintText,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboardType,
      style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusSm),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusSm),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusSm),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
      ),
      validator: (v) {
        if (label == '名称' && (v == null || v.trim().isEmpty)) return '请输入名称';
        return null;
      },
    );
  }

  Widget _dateField({
    required String label,
    required TextEditingController ctrl,
  }) {
    return GestureDetector(
      onTap: () => _pickDate(ctrl),
      child: AbsorbPointer(
        child: _textField(label: label, ctrl: ctrl, hintText: '选择日期'),
      ),
    );
  }
}

class _TimeRangeEntry {
  final TextEditingController startCtrl;
  final TextEditingController endCtrl;

  _TimeRangeEntry({required this.startCtrl, required this.endCtrl});
}
