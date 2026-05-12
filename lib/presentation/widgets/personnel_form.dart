import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/military_ranks.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../domain/entities/personnel.dart';
import '../../domain/entities/unavailable_time.dart';
import '../../domain/entities/enums.dart';

class PersonnelForm extends StatefulWidget {
  final Personnel? initial;
  final Function(Personnel) onSave;
  final List<String> availableDutyRoles;

  const PersonnelForm({super.key, this.initial, required this.onSave, this.availableDutyRoles = const []});

  @override
  State<PersonnelForm> createState() => _PersonnelFormState();
}

class _PersonnelFormState extends State<PersonnelForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _squadCtrl;
  late final TextEditingController _platoonCtrl;
  late final TextEditingController _customStatusLabelCtrl;
  late String _selectedRank;
  late PersonnelStatus _status;
  late bool _isNewRecruit;
  late List<String> _dutyRoles;

  late List<UnavailableTime> _unavailableTimes;
  late List<FixedShiftPeriod> _fixedShiftPeriods;

  bool _enableAvailableOnly = false;
  TimeOfDay? _availableStartTime;
  TimeOfDay? _availableEndTime;
  bool _availableIsDaily = true;
  final Set<int> _availableWeekdays = {};
  DateTime? _availableEndDate;

  DateTime? _leaveStartDate;
  DateTime? _leaveEndDate;

  DateTime? _vacationStartDate;
  DateTime? _vacationEndDate;

  DateTime? _outDate;
  TimeOfDay? _outStartTime;
  TimeOfDay? _outEndTime;

  DateTime? _trainingStartDate;
  DateTime? _trainingEndDate;
  TimeOfDay? _trainingStartTime;
  TimeOfDay? _trainingEndTime;
  bool _trainingIsDaily = true;
  final Set<int> _trainingWeekdays = {};

  DateTime? _rotationalRestStartDate;
  DateTime? _rotationalRestEndDate;
  TimeOfDay? _rotationalRestStartTime;
  TimeOfDay? _rotationalRestEndTime;
  final Set<int> _rotationalRestWeekdays = {};

  static const List<String> _fallbackDutyRoles = [
    '领班员',
    '主哨',
    '副哨',
  ];

  @override
  void initState() {
    super.initState();
    final p = widget.initial;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _squadCtrl = TextEditingController(text: p?.squad ?? '');
    _platoonCtrl = TextEditingController(text: p?.platoon ?? '');
    _customStatusLabelCtrl = TextEditingController(text: p?.customStatusLabel ?? '');
    _selectedRank = p?.rank ?? militaryRanks.first;
    _status = p?.status ?? PersonnelStatus.active;
    _isNewRecruit = p?.isNewRecruit ?? false;
    _dutyRoles = List<String>.from(p?.dutyRoles ?? []);
    _unavailableTimes = List<UnavailableTime>.from(p?.unavailableTimes ?? []);
    _fixedShiftPeriods = List<FixedShiftPeriod>.from(p?.fixedShiftPeriods ?? []);

    _initAvailableOnly();
    _initLeave();
    _initVacation();
    _initOut();
    _initTraining();
    _initRotationalRest();
  }

  void _initRotationalRest() {
    if (_status != PersonnelStatus.rotationalRest) return;
    final entries = _unavailableTimes.where((u) => !u.isAvailableOnly && u.isRecurring).toList();
    if (entries.isEmpty) return;
    _rotationalRestStartDate = DateTime(entries.first.startDatetime.year, entries.first.startDatetime.month, entries.first.startDatetime.day);
    _rotationalRestEndDate = entries.first.recurringEndDate != null
        ? DateTime(entries.first.recurringEndDate!.year, entries.first.recurringEndDate!.month, entries.first.recurringEndDate!.day)
        : null;
    _rotationalRestStartTime = TimeOfDay(hour: entries.first.startDatetime.hour, minute: entries.first.startDatetime.minute);
    _rotationalRestEndTime = TimeOfDay(hour: entries.first.endDatetime.hour, minute: entries.first.endDatetime.minute);
    _rotationalRestWeekdays.addAll(entries.first.weekdays);
  }

  void _initAvailableOnly() {
    final entries = _unavailableTimes.where((u) => u.isAvailableOnly).toList();
    if (entries.isEmpty) return;
    _enableAvailableOnly = true;
    final entry = entries.first;
    _availableStartTime = TimeOfDay(hour: entry.startDatetime.hour, minute: entry.startDatetime.minute);
    _availableEndTime = TimeOfDay(hour: entry.endDatetime.hour, minute: entry.endDatetime.minute);
    _availableIsDaily = entry.recurringType == 'daily';
    _availableWeekdays.addAll(entry.weekdays);
    _availableEndDate = entry.recurringEndDate;
  }

  void _initLeave() {
    if (_status != PersonnelStatus.leave) return;
    final entries = _unavailableTimes.where((u) => !u.isAvailableOnly && !u.isRecurring).toList();
    if (entries.isEmpty) return;
    _leaveStartDate = DateTime(entries.first.startDatetime.year, entries.first.startDatetime.month, entries.first.startDatetime.day);
    _leaveEndDate = DateTime(entries.first.endDatetime.year, entries.first.endDatetime.month, entries.first.endDatetime.day);
  }

  void _initVacation() {
    if (_status != PersonnelStatus.vacation) return;
    final entries = _unavailableTimes.where((u) => !u.isAvailableOnly && !u.isRecurring).toList();
    if (entries.isEmpty) return;
    _vacationStartDate = DateTime(entries.first.startDatetime.year, entries.first.startDatetime.month, entries.first.startDatetime.day);
    _vacationEndDate = DateTime(entries.first.endDatetime.year, entries.first.endDatetime.month, entries.first.endDatetime.day);
  }

  void _initOut() {
    if (_status != PersonnelStatus.out) return;
    final entries = _unavailableTimes.where((u) => !u.isAvailableOnly && !u.isRecurring).toList();
    if (entries.isEmpty) return;
    _outDate = DateTime(entries.first.startDatetime.year, entries.first.startDatetime.month, entries.first.startDatetime.day);
    _outStartTime = TimeOfDay(hour: entries.first.startDatetime.hour, minute: entries.first.startDatetime.minute);
    _outEndTime = TimeOfDay(hour: entries.first.endDatetime.hour, minute: entries.first.endDatetime.minute);
  }

  void _initTraining() {
    if (_status != PersonnelStatus.training) return;
    final entries = _unavailableTimes.where((u) => !u.isAvailableOnly && u.isRecurring).toList();
    if (entries.isEmpty) return;
    _trainingStartDate = DateTime(entries.first.startDatetime.year, entries.first.startDatetime.month, entries.first.startDatetime.day);
    _trainingEndDate = entries.first.recurringEndDate != null
        ? DateTime(entries.first.recurringEndDate!.year, entries.first.recurringEndDate!.month, entries.first.recurringEndDate!.day)
        : null;
    _trainingStartTime = TimeOfDay(hour: entries.first.startDatetime.hour, minute: entries.first.startDatetime.minute);
    _trainingEndTime = TimeOfDay(hour: entries.first.endDatetime.hour, minute: entries.first.endDatetime.minute);
    _trainingIsDaily = entries.first.recurringType == 'daily';
    _trainingWeekdays.addAll(entries.first.weekdays);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _squadCtrl.dispose();
    _platoonCtrl.dispose();
    _customStatusLabelCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final now = DateTime.now();
    final times = _buildUnavailableTimesForStatus();

    final base = widget.initial ?? Personnel(
      name: '',
      rank: '',
      squad: '',
      platoon: '',
    );
    final result = base.copyWith(
      name: _nameCtrl.text.trim(),
      rank: _selectedRank,
      squad: _squadCtrl.text.trim(),
      platoon: _platoonCtrl.text.trim(),
      status: _status,
      isNewRecruit: _isNewRecruit,
      customStatusLabel: _customStatusLabelCtrl.text.trim().isEmpty ? null : _customStatusLabelCtrl.text.trim(),
      dutyRoles: _dutyRoles,
      unavailableTimes: times,
      fixedShiftPeriods: _fixedShiftPeriods,
      updatedAt: now,
    );
    widget.onSave(result);
  }

  List<UnavailableTime> _buildUnavailableTimesForStatus() {
    final times = <UnavailableTime>[];
    switch (_status) {
      case PersonnelStatus.active:
        if (_enableAvailableOnly && _availableStartTime != null && _availableEndTime != null) {
          final now = DateTime.now();
          times.add(UnavailableTime(
            personnelId: widget.initial?.id ?? 0,
            mode: AvailabilityMode.availableOnly,
            startDatetime: DateTime(now.year, now.month, now.day, _availableStartTime!.hour, _availableStartTime!.minute),
            endDatetime: DateTime(now.year, now.month, now.day, _availableEndTime!.hour, _availableEndTime!.minute),
            reason: '仅可用时段',
            isRecurring: true,
            recurringType: _availableIsDaily ? 'daily' : 'weekly',
            weekdays: _availableIsDaily ? [] : _availableWeekdays.toList()..sort(),
            recurringEndDate: _availableEndDate != null
                ? DateTime(_availableEndDate!.year, _availableEndDate!.month, _availableEndDate!.day, 23, 59)
                : null,
          ));
        }
        break;
      case PersonnelStatus.vacation:
        if (_vacationStartDate != null && _vacationEndDate != null) {
          times.add(UnavailableTime(
            personnelId: widget.initial?.id ?? 0,
            mode: AvailabilityMode.unavailable,
            startDatetime: DateTime(_vacationStartDate!.year, _vacationStartDate!.month, _vacationStartDate!.day),
            endDatetime: DateTime(_vacationEndDate!.year, _vacationEndDate!.month, _vacationEndDate!.day, 23, 59),
            reason: '休假',
            isRecurring: false,
          ));
        }
        break;
      case PersonnelStatus.leave:
        if (_leaveStartDate != null && _leaveEndDate != null) {
          times.add(UnavailableTime(
            personnelId: widget.initial?.id ?? 0,
            mode: AvailabilityMode.unavailable,
            startDatetime: DateTime(_leaveStartDate!.year, _leaveStartDate!.month, _leaveStartDate!.day),
            endDatetime: DateTime(_leaveEndDate!.year, _leaveEndDate!.month, _leaveEndDate!.day, 23, 59),
            reason: '请假',
            isRecurring: false,
          ));
        }
        break;
      case PersonnelStatus.out:
        if (_outDate != null && _outStartTime != null && _outEndTime != null) {
          times.add(UnavailableTime(
            personnelId: widget.initial?.id ?? 0,
            mode: AvailabilityMode.unavailable,
            startDatetime: DateTime(_outDate!.year, _outDate!.month, _outDate!.day, _outStartTime!.hour, _outStartTime!.minute),
            endDatetime: DateTime(_outDate!.year, _outDate!.month, _outDate!.day, _outEndTime!.hour, _outEndTime!.minute),
            reason: '外出',
            isRecurring: false,
          ));
        }
        break;
      case PersonnelStatus.training:
        if (_trainingStartDate != null && _trainingStartTime != null && _trainingEndTime != null) {
          times.add(UnavailableTime(
            personnelId: widget.initial?.id ?? 0,
            mode: AvailabilityMode.unavailable,
            startDatetime: DateTime(_trainingStartDate!.year, _trainingStartDate!.month, _trainingStartDate!.day, _trainingStartTime!.hour, _trainingStartTime!.minute),
            endDatetime: DateTime(_trainingStartDate!.year, _trainingStartDate!.month, _trainingStartDate!.day, _trainingEndTime!.hour, _trainingEndTime!.minute),
            reason: '训练',
            isRecurring: true,
            recurringType: _trainingIsDaily ? 'daily' : 'weekly',
            weekdays: _trainingIsDaily ? [] : _trainingWeekdays.toList()..sort(),
            recurringEndDate: _trainingEndDate != null
                ? DateTime(_trainingEndDate!.year, _trainingEndDate!.month, _trainingEndDate!.day, 23, 59)
                : null,
          ));
        }
        break;
      case PersonnelStatus.rotationalRest:
        if (_rotationalRestStartDate != null && _rotationalRestStartTime != null && _rotationalRestEndTime != null) {
          times.add(UnavailableTime(
            personnelId: widget.initial?.id ?? 0,
            mode: AvailabilityMode.unavailable,
            startDatetime: DateTime(_rotationalRestStartDate!.year, _rotationalRestStartDate!.month, _rotationalRestStartDate!.day, _rotationalRestStartTime!.hour, _rotationalRestStartTime!.minute),
            endDatetime: DateTime(_rotationalRestStartDate!.year, _rotationalRestStartDate!.month, _rotationalRestStartDate!.day, _rotationalRestEndTime!.hour, _rotationalRestEndTime!.minute),
            reason: '轮休',
            isRecurring: true,
            recurringType: 'weekly',
            weekdays: _rotationalRestWeekdays.toList()..sort(),
            recurringEndDate: _rotationalRestEndDate != null
                ? DateTime(_rotationalRestEndDate!.year, _rotationalRestEndDate!.month, _rotationalRestEndDate!.day, 23, 59)
                : null,
          ));
        }
        break;
      case PersonnelStatus.companyDutyOfficer:
      case PersonnelStatus.custom:
        break;
    }
    return times;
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
            _buildBasicFields(),
            const SizedBox(height: AppConstants.spacingMd),
            _buildDutyRoleSection(),
            const SizedBox(height: AppConstants.spacingMd),
            _buildFixedShiftPeriodsSection(),
            const SizedBox(height: AppConstants.spacingMd),
            _buildStatusConfigSection(),
            const SizedBox(height: AppConstants.spacingMd),
            _buildCustomStatusLabelField(),
            const SizedBox(height: AppConstants.spacingMd),
            Row(
              children: [
                const Text('新兵', style: TextStyle(fontWeight: FontWeight.w500)),
                const Spacer(),
                Switch(
                  value: _isNewRecruit,
                  activeThumbColor: AppColors.primary,
                  onChanged: (v) => setState(() => _isNewRecruit = v),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingLg),
            ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textOnPrimary,
              ),
              child: Text(widget.initial != null ? '保存修改' : '添加人员'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: _nameCtrl,
          decoration: const InputDecoration(labelText: '姓名 *'),
          validator: (v) => (v == null || v.trim().isEmpty) ? '请输入姓名' : null,
        ),
        const SizedBox(height: AppConstants.spacingMd),
        DropdownButtonFormField<String>(
          initialValue: _selectedRank,
          decoration: const InputDecoration(labelText: '军衔 *'),
          items: militaryRanks.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
          onChanged: (v) { if (v != null) setState(() => _selectedRank = v); },
        ),
        const SizedBox(height: AppConstants.spacingMd),
        DropdownButtonFormField<PersonnelStatus>(
          initialValue: _status,
          decoration: const InputDecoration(labelText: '状态 *'),
          items: PersonnelStatus.values.map((s) => DropdownMenuItem(value: s, child: Text(s.label))).toList(),
          onChanged: (v) {
            if (v != null) setState(() => _status = v);
          },
        ),
        const SizedBox(height: AppConstants.spacingMd),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _squadCtrl,
                decoration: const InputDecoration(labelText: '中队'),
                validator: (v) => (v == null || v.trim().isEmpty) ? '请输入中队' : null,
              ),
            ),
            const SizedBox(width: AppConstants.spacingMd),
            Expanded(
              child: TextFormField(
                controller: _platoonCtrl,
                decoration: const InputDecoration(labelText: '排'),
                validator: (v) => (v == null || v.trim().isEmpty) ? '请输入排' : null,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDutyRoleSection() {
    final roles = widget.availableDutyRoles.isEmpty ? _fallbackDutyRoles : widget.availableDutyRoles;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('可站岗位', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text('职责匹配模式下只排在已选岗位上。不选表示不限制', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textHint)),
        const SizedBox(height: AppConstants.spacingSm),
        roles.isEmpty
            ? Text('暂无哨位岗位配置，请先在哨位管理中设置岗位', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textHint))
            : Wrap(
                spacing: 8,
                runSpacing: 8,
                children: roles.map((role) {
            final selected = _dutyRoles.contains(role);
            return FilterChip(
              label: Text(role),
              selected: selected,
              selectedColor: AppColors.primaryMuted,
              checkmarkColor: AppColors.primary,
              onSelected: (v) {
                setState(() {
                  if (v) {
                    _dutyRoles.add(role);
                  } else {
                    _dutyRoles.remove(role);
                  }
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildFixedShiftPeriodsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('固定值班时段', style: TextStyle(fontWeight: FontWeight.w600)),
            const Spacer(),
            TextButton.icon(
              icon: const Icon(Icons.add, size: 18),
              label: const Text('添加时段'),
              onPressed: () {
                setState(() {
                  _fixedShiftPeriods.add(const FixedShiftPeriod(
                    startTime: '08:00',
                    endTime: '12:00',
                    label: '',
                  ));
                });
              },
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text('设置后该人员仅在此时间段内参与排哨', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textHint)),
        const SizedBox(height: AppConstants.spacingSm),
        if (_fixedShiftPeriods.isEmpty)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppConstants.radiusSm),
              border: Border.all(color: AppColors.border),
            ),
            child: const Text('未设置固定时段，该人员可被排到任意时段', style: TextStyle(color: Colors.grey)),
          )
        else
          ...List.generate(_fixedShiftPeriods.length, (index) {
            final period = _fixedShiftPeriods[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          initialValue: period.label,
                          decoration: const InputDecoration(
                            labelText: '标签',
                            hintText: '如：早班',
                            isDense: true,
                          ),
                          onChanged: (v) {
                            _fixedShiftPeriods[index] = period.copyWith(label: v);
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                        onPressed: () {
                          setState(() => _fixedShiftPeriods.removeAt(index));
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: _buildTimeInput(label: '开始', initial: period.startTime, onChanged: (v) {
                        _fixedShiftPeriods[index] = period.copyWith(startTime: v);
                      })),
                      const SizedBox(width: 8),
                      Expanded(child: _buildTimeInput(label: '结束', initial: period.endTime, onChanged: (v) {
                        _fixedShiftPeriods[index] = period.copyWith(endTime: v);
                      })),
                    ],
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  Widget _buildTimeInput({required String label, required String initial, required Function(String) onChanged}) {
    final ctrl = TextEditingController(text: initial);
    return TextFormField(
      controller: ctrl,
      decoration: InputDecoration(labelText: label, hintText: 'HH:mm', isDense: true),
      onChanged: onChanged,
    );
  }

  Widget _buildStatusConfigSection() {
    switch (_status) {
      case PersonnelStatus.active:
        return _buildActiveSection();
      case PersonnelStatus.vacation:
        return _buildVacationSection();
      case PersonnelStatus.leave:
        return _buildLeaveSection();
      case PersonnelStatus.out:
        return _buildOutSection();
      case PersonnelStatus.rotationalRest:
        return _buildRotationalRestSection();
      case PersonnelStatus.training:
        return _buildTrainingSection();
      case PersonnelStatus.companyDutyOfficer:
        return _buildCompanyDutyOfficerSection();
      case PersonnelStatus.custom:
        return _buildCustomSection();
    }
  }

  Widget _buildActiveSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoCard(
          icon: Icons.check_circle_outline,
          color: Colors.green,
          title: '在岗状态',
          message: '在岗人员可正常参与排哨。若需限制值班窗口，请开启下方开关。',
        ),
        const SizedBox(height: 12),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('启用仅可用时段限制'),
          subtitle: const Text('开启后仅在指定时间段内可值班，其余时间视为不可用'),
          value: _enableAvailableOnly,
          activeThumbColor: AppColors.primary,
          onChanged: (v) => setState(() => _enableAvailableOnly = v),
        ),
        if (_enableAvailableOnly) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _buildTimePicker(label: '开始时间', value: _availableStartTime, onTap: () => _pickTime(initial: _availableStartTime ?? const TimeOfDay(hour: 9, minute: 0), onPicked: (t) => setState(() => _availableStartTime = t)))),
              const SizedBox(width: 12),
              Expanded(child: _buildTimePicker(label: '结束时间', value: _availableEndTime, onTap: () => _pickTime(initial: _availableEndTime ?? const TimeOfDay(hour: 17, minute: 0), onPicked: (t) => setState(() => _availableEndTime = t)))),
            ],
          ),
          const SizedBox(height: 12),
          RadioGroup<bool>(
            groupValue: _availableIsDaily,
            onChanged: (v) => setState(() => _availableIsDaily = v!),
            child: Row(
            children: [
              Expanded(
                child: RadioListTile<bool>(
                  title: const Text('每天', style: TextStyle(fontSize: 14)),
                  value: true,
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              Expanded(
                child: RadioListTile<bool>(
                  title: const Text('指定星期', style: TextStyle(fontSize: 14)),
                  value: false,
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
          ),
          if (!_availableIsDaily) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: const ['周一', '周二', '周三', '周四', '周五', '周六', '周日'].asMap().entries.map((e) {
                final wd = e.key + 1;
                return FilterChip(
                  label: Text(e.value),
                  selected: _availableWeekdays.contains(wd),
                  onSelected: (sel) => setState(() => sel ? _availableWeekdays.add(wd) : _availableWeekdays.remove(wd)),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 12),
          _buildDateSelector(label: '结束日期', value: _availableEndDate, onTap: () => _pickDate(
            initial: _availableEndDate ?? DateTime.now().add(const Duration(days: 180)),
            onPicked: (d) => setState(() => _availableEndDate = d),
          )),
        ],
      ],
    );
  }

  Widget _buildVacationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoCard(
          icon: Icons.beach_access,
          color: Colors.orange,
          title: '休假状态',
          message: '休假期间全天不可排哨。请设置休假日期范围。',
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildDateSelector(label: '开始日期', value: _vacationStartDate, onTap: () => _pickDate(
              initial: _vacationStartDate ?? DateTime.now(),
              onPicked: (d) => setState(() {
                _vacationStartDate = d;
                if (_vacationEndDate != null && _vacationEndDate!.isBefore(d)) _vacationEndDate = d;
              }),
            ))),
            const SizedBox(width: 12),
            Expanded(child: _buildDateSelector(label: '结束日期', value: _vacationEndDate, onTap: () => _pickDate(
              initial: _vacationEndDate ?? _vacationStartDate ?? DateTime.now(),
              firstDate: _vacationStartDate,
              onPicked: (d) => setState(() => _vacationEndDate = d),
            ))),
          ],
        ),
      ],
    );
  }

  Widget _buildLeaveSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoCard(
          icon: Icons.sick_outlined,
          color: Colors.red,
          title: '请假状态',
          message: '请假期间全天不可排哨。请设置请假日期范围。',
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildDateSelector(label: '开始日期', value: _leaveStartDate, onTap: () => _pickDate(
              initial: _leaveStartDate ?? DateTime.now(),
              onPicked: (d) => setState(() {
                _leaveStartDate = d;
                if (_leaveEndDate != null && _leaveEndDate!.isBefore(d)) _leaveEndDate = d;
              }),
            ))),
            const SizedBox(width: 12),
            Expanded(child: _buildDateSelector(label: '结束日期', value: _leaveEndDate, onTap: () => _pickDate(
              initial: _leaveEndDate ?? _leaveStartDate ?? DateTime.now(),
              firstDate: _leaveStartDate,
              onPicked: (d) => setState(() => _leaveEndDate = d),
            ))),
          ],
        ),
      ],
    );
  }

  Widget _buildOutSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoCard(
          icon: Icons.directions_walk,
          color: Colors.blue,
          title: '外出状态',
          message: '外出期间在指定日期和时间段内不可排哨。',
        ),
        const SizedBox(height: 12),
        _buildDateSelector(label: '外出日期', value: _outDate, onTap: () => _pickDate(
          initial: _outDate ?? DateTime.now(),
          onPicked: (d) => setState(() => _outDate = d),
        )),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildTimePicker(label: '开始时间', value: _outStartTime, onTap: () => _pickTime(
              initial: _outStartTime ?? const TimeOfDay(hour: 8, minute: 0),
              onPicked: (t) => setState(() => _outStartTime = t),
            ))),
            const SizedBox(width: 12),
            Expanded(child: _buildTimePicker(label: '结束时间', value: _outEndTime, onTap: () => _pickTime(
              initial: _outEndTime ?? const TimeOfDay(hour: 17, minute: 0),
              onPicked: (t) => setState(() => _outEndTime = t),
            ))),
          ],
        ),
      ],
    );
  }

  Widget _buildTrainingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoCard(
          icon: Icons.fitness_center,
          color: Colors.teal,
          title: '训练状态',
          message: '训练期间在指定的重复时间段内不可排哨。',
        ),
        const SizedBox(height: 12),
        _buildDateSelector(label: '起始日期', value: _trainingStartDate, onTap: () => _pickDate(
          initial: _trainingStartDate ?? DateTime.now(),
          onPicked: (d) => setState(() => _trainingStartDate = d),
        )),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildTimePicker(label: '训练开始', value: _trainingStartTime, onTap: () => _pickTime(
              initial: _trainingStartTime ?? const TimeOfDay(hour: 8, minute: 0),
              onPicked: (t) => setState(() => _trainingStartTime = t),
            ))),
            const SizedBox(width: 12),
            Expanded(child: _buildTimePicker(label: '训练结束', value: _trainingEndTime, onTap: () => _pickTime(
              initial: _trainingEndTime ?? const TimeOfDay(hour: 17, minute: 0),
              onPicked: (t) => setState(() => _trainingEndTime = t),
            ))),
          ],
        ),
        const SizedBox(height: 12),
        RadioGroup<bool>(
          groupValue: _trainingIsDaily,
          onChanged: (v) => setState(() => _trainingIsDaily = v!),
          child: Row(
            children: [
              Expanded(
                child: RadioListTile<bool>(
                  title: const Text('每天'),
                  value: true,
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              Expanded(
                child: RadioListTile<bool>(
                  title: const Text('指定星期', style: TextStyle(fontSize: 14)),
                  value: false,
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ),
        if (!_trainingIsDaily) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const ['周一', '周二', '周三', '周四', '周五', '周六', '周日'].asMap().entries.map((e) {
              final wd = e.key + 1;
              return FilterChip(
                label: Text(e.value),
                selected: _trainingWeekdays.contains(wd),
                onSelected: (sel) => setState(() => sel ? _trainingWeekdays.add(wd) : _trainingWeekdays.remove(wd)),
              );
            }).toList(),
          ),
        ],
        const SizedBox(height: 12),
        _buildDateSelector(label: '结束日期（选填）', value: _trainingEndDate, onTap: () => _pickDate(
          initial: _trainingEndDate ?? DateTime.now().add(const Duration(days: 90)),
          firstDate: _trainingStartDate,
          onPicked: (d) => setState(() => _trainingEndDate = d),
        )),
      ],
    );
  }

  Widget _buildRotationalRestSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoCard(
          icon: Icons.bedtime,
          color: Colors.deepPurple,
          title: '轮休状态',
          message: '轮休期间按每周指定的时间段不可排哨。请设置起始日期、周几和时间段。',
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildDateSelector(label: '开始日期', value: _rotationalRestStartDate, onTap: () => _pickDate(
              initial: _rotationalRestStartDate ?? DateTime.now(),
              onPicked: (d) => setState(() {
                _rotationalRestStartDate = d;
                if (_rotationalRestEndDate != null && _rotationalRestEndDate!.isBefore(d)) _rotationalRestEndDate = d;
              }),
            ))),
            const SizedBox(width: 12),
            Expanded(child: _buildDateSelector(label: '结束日期', value: _rotationalRestEndDate, onTap: () => _pickDate(
              initial: _rotationalRestEndDate ?? _rotationalRestStartDate ?? DateTime.now().add(const Duration(days: 30)),
              firstDate: _rotationalRestStartDate,
              onPicked: (d) => setState(() => _rotationalRestEndDate = d),
            ))),
          ],
        ),
        const SizedBox(height: 12),
        const Text('周几限制', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: const ['周一', '周二', '周三', '周四', '周五', '周六', '周日'].asMap().entries.map((e) {
            final wd = e.key + 1;
            return FilterChip(
              label: Text(e.value),
              selected: _rotationalRestWeekdays.contains(wd),
              onSelected: (sel) => setState(() => sel ? _rotationalRestWeekdays.add(wd) : _rotationalRestWeekdays.remove(wd)),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildTimePicker(label: '开始时间', value: _rotationalRestStartTime, onTap: () => _pickTime(
              initial: _rotationalRestStartTime ?? const TimeOfDay(hour: 8, minute: 0),
              onPicked: (t) => setState(() => _rotationalRestStartTime = t),
            ))),
            const SizedBox(width: 12),
            Expanded(child: _buildTimePicker(label: '结束时间', value: _rotationalRestEndTime, onTap: () => _pickTime(
              initial: _rotationalRestEndTime ?? const TimeOfDay(hour: 18, minute: 0),
              onPicked: (t) => setState(() => _rotationalRestEndTime = t),
            ))),
          ],
        ),
      ],
    );
  }

  Widget _buildCompanyDutyOfficerSection() {
    return _buildInfoCard(
      icon: Icons.stars,
      color: Colors.purple,
      title: '连值班员状态',
      message: '连值班员不参与本周的排哨。在人员管理页面可指定本周连值班员。',
    );
  }

  Widget _buildCustomSection() {
    return _buildInfoCard(
      icon: Icons.tune,
      color: Colors.teal,
      title: '自定义状态',
      message: '请在下方填写自定义状态名称。该状态下不参与排哨。',
    );
  }

  Widget _buildCustomStatusLabelField() {
    final isCustom = _status == PersonnelStatus.custom;
    return TextFormField(
      controller: _customStatusLabelCtrl,
      decoration: InputDecoration(
        labelText: isCustom ? '自定义状态名称 *' : '自定义状态备注',
        hintText: isCustom ? '请输入状态名称，如：病假、出差、培训' : '选填，用于补充说明当前状态',
      ),
      validator: isCustom ? (v) => (v == null || v.trim().isEmpty) ? '请输入自定义状态名称' : null : null,
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required Color color,
    required String title,
    required String message,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppConstants.radiusSm),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: color)),
                const SizedBox(height: 2),
                Text(message, style: AppTextStyles.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateSelector({required String label, required DateTime? value, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: InputDecorator(
        decoration: InputDecoration(labelText: label, isDense: true),
        child: Text(value != null ? '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}' : '请选择'),
      ),
    );
  }

  Widget _buildTimePicker({required String label, required TimeOfDay? value, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: InputDecorator(
        decoration: InputDecoration(labelText: label, isDense: true),
        child: Text(value != null ? '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}' : '请选择'),
      ),
    );
  }

  Future<void> _pickDate({required DateTime initial, required Function(DateTime) onPicked, DateTime? firstDate}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate ?? DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) onPicked(picked);
  }

  Future<void> _pickTime({required TimeOfDay initial, required Function(TimeOfDay) onPicked}) async {
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null && mounted) onPicked(picked);
  }
}
