import 'dart:io';

import 'package:excel/excel.dart';

import '../../domain/entities/enums.dart';
import '../../domain/entities/personnel.dart';
import '../../domain/repositories/import_export_repository.dart';

const _headerNames = ['姓名', '军衔', '中队', '排', '状态', '职责角色', '新兵', '缓训天数'];
const _statusLabelMap = {
  '在岗': PersonnelStatus.active,
  '休假': PersonnelStatus.vacation,
  '请假': PersonnelStatus.leave,
  '外出': PersonnelStatus.out,
  '轮休': PersonnelStatus.rotationalRest,
  '训练': PersonnelStatus.training,
  '连值班员': PersonnelStatus.companyDutyOfficer,
  '自定义': PersonnelStatus.custom,
};

String _statusEnumToLabel(PersonnelStatus status) {
  for (final entry in _statusLabelMap.entries) {
    if (entry.value == status) return entry.key;
  }
  return '在岗';
}

String? _cellString(Data? cell) {
  if (cell == null || cell.value == null) return null;
  final s = cell.value.toString();
  if (s.isEmpty) return null;
  return s;
}

class ImportExportRepositoryImpl implements ImportExportRepository {
  ImportExportRepositoryImpl();

  @override
  Future<List<Personnel>> importPersonnel(String filePath) async {
    final bytes = File(filePath).readAsBytesSync();
    final excel = Excel.decodeBytes(bytes);

    Sheet? found;
    for (final s in excel.tables.values) {
      if (s.rows.isNotEmpty && s.rows.length > 1) {
        found = s;
        break;
      }
    }
    final sheet = found ?? excel.tables.values.first;

    if (sheet.rows.isEmpty) return [];

    final headerRow = sheet.rows.first;
    final colMap = <String, int>{};
    for (var c = 0; c < headerRow.length; c++) {
      final h = _cellString(headerRow[c]);
      if (h != null && _headerNames.contains(h)) {
        colMap[h] = c;
      }
    }

    if (colMap.isEmpty) return [];

    final personnel = <Personnel>[];
    for (var r = 1; r < sheet.rows.length; r++) {
      final row = sheet.rows[r];
      final name = _cellAt(row, colMap, '姓名');
      if (name == null || name.trim().isEmpty) continue;

      final rank = _cellAt(row, colMap, '军衔') ?? '';
      final squad = _cellAt(row, colMap, '中队') ?? '';
      final platoon = _cellAt(row, colMap, '排') ?? '';

      final statusLabel = _cellAt(row, colMap, '状态') ?? '在岗';
      final status = _statusLabelMap[statusLabel] ?? PersonnelStatus.active;

      final dutyRolesStr = _cellAt(row, colMap, '职责角色') ?? '';
      final dutyRoles = dutyRolesStr.isEmpty
          ? <String>[]
          : dutyRolesStr.split(RegExp(r'[,，]')).map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

      final isNewRecruitStr = _cellAt(row, colMap, '新兵') ?? '否';
      final isNewRecruit = isNewRecruitStr == '是';

      final graceDaysStr = _cellAt(row, colMap, '缓训天数');
      final recruitGraceDays = graceDaysStr != null ? int.tryParse(graceDaysStr) : null;

      personnel.add(Personnel(
        name: name.trim(),
        rank: rank.trim(),
        squad: squad.trim(),
        platoon: platoon.trim(),
        status: status,
        dutyRoles: dutyRoles,
        isNewRecruit: isNewRecruit,
        recruitGraceDays: recruitGraceDays,
      ));
    }

    return personnel;
  }

  @override
  Future<void> exportPersonnel(List<Personnel> personnel, String filePath) async {
    final excel = Excel.createExcel();
    final sheet = excel['Sheet1'];

    for (var c = 0; c < _headerNames.length; c++) {
      final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: 0));
      cell.value = TextCellValue(_headerNames[c]);
    }

    for (var r = 0; r < personnel.length; r++) {
      final p = personnel[r];
      final rowIdx = r + 1;
      _setCellText(sheet, rowIdx, 0, p.name);
      _setCellText(sheet, rowIdx, 1, p.rank);
      _setCellText(sheet, rowIdx, 2, p.squad);
      _setCellText(sheet, rowIdx, 3, p.platoon);
      _setCellText(sheet, rowIdx, 4, _statusEnumToLabel(p.status));
      _setCellText(sheet, rowIdx, 5, p.dutyRoles.join(','));
      _setCellText(sheet, rowIdx, 6, p.isNewRecruit ? '是' : '否');
      _setCellText(sheet, rowIdx, 7, p.recruitGraceDays?.toString() ?? '');
    }

    final bytes = excel.encode()!;
    final file = File(filePath);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes);
  }

  @override
  Future<void> exportStatistics(Map<String, dynamic> data, String filePath) async {
    final excel = Excel.createExcel();
    final sheet = excel['Sheet1'];

    _setCellText(sheet, 0, 0, '统计项');
    _setCellText(sheet, 0, 1, '值');

    final entries = data.entries.toList();
    for (var i = 0; i < entries.length; i++) {
      _setCellText(sheet, i + 1, 0, entries[i].key);
      _setCellText(sheet, i + 1, 1, entries[i].value.toString());
    }

    final bytes = excel.encode()!;
    final file = File(filePath);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes);
  }

  String? _cellAt(List<Data?> row, Map<String, int> colMap, String header) {
    final col = colMap[header];
    if (col == null || col >= row.length) return null;
    return _cellString(row[col]);
  }

  void _setCellText(Sheet sheet, int row, int col, String text) {
    final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row));
    cell.value = TextCellValue(text);
  }
}
