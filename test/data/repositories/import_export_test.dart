import 'dart:io';

import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:schedule_system_plus/data/repositories/import_export_repository_impl.dart';
import 'package:schedule_system_plus/domain/entities/enums.dart';
import 'package:schedule_system_plus/domain/entities/personnel.dart';

void _createTestExcel(String filePath, {required List<List<String>> rows}) {
  final excel = Excel.createExcel();
  final sheet = excel['Sheet1'];

  for (var r = 0; r < rows.length; r++) {
    for (var c = 0; c < rows[r].length; c++) {
      final cell = sheet.cell(CellIndex.indexByColumnRow(
        columnIndex: c,
        rowIndex: r,
      ));
      cell.value = TextCellValue(rows[r][c]);
    }
  }

  final bytes = excel.encode()!;
  File(filePath).writeAsBytesSync(bytes);
}

void main() {
  late ImportExportRepositoryImpl repo;
  late String tempDir;

  setUp(() {
    repo = ImportExportRepositoryImpl();
    tempDir = Directory.systemTemp.createTempSync('import_export_test_').path;
  });

  tearDown(() {
    try {
      Directory(tempDir).deleteSync(recursive: true);
    } catch (_) {}
  });

  group('importPersonnel', () {
    test('normal: reads .xlsx with 3 personnel, returns 3 Personnel', () async {
      final filePath = '$tempDir/test_import.xlsx';
      _createTestExcel(filePath, rows: [
        ['姓名', '军衔', '中队', '排', '状态', '职责角色', '新兵', '缓训天数'],
        ['张三', '上等兵', '1中队', '1排', '在岗', '哨兵', '否', ''],
        ['李四', '列兵', '2中队', '2排', '休假', '哨兵,巡逻', '是', '30'],
        ['王五', '下士', '1中队', '3排', '训练', '班长', '否', ''],
      ]);

      final result = await repo.importPersonnel(filePath);

      expect(result.length, 3);
      expect(result[0].name, '张三');
      expect(result[0].rank, '上等兵');
      expect(result[0].squad, '1中队');
      expect(result[0].platoon, '1排');
      expect(result[0].status, PersonnelStatus.active);
      expect(result[0].dutyRoles, ['哨兵']);
      expect(result[0].isNewRecruit, false);
      expect(result[0].recruitGraceDays, isNull);

      expect(result[1].name, '李四');
      expect(result[1].isNewRecruit, true);
      expect(result[1].recruitGraceDays, 30);
      expect(result[1].dutyRoles, ['哨兵', '巡逻']);

      expect(result[2].name, '王五');
      expect(result[2].status, PersonnelStatus.training);
      expect(result[2].dutyRoles, ['班长']);
    });

    test('invalid: rows missing required fields return validation errors', () async {
      final filePath = '$tempDir/test_import_invalid.xlsx';
      _createTestExcel(filePath, rows: [
        ['姓名', '军衔', '中队', '排', '状态', '职责角色', '新兵', '缓训天数'],
        ['', '上等兵', '1中队', '1排', '在岗', '', '否', ''], // missing name → skipped
        ['李四', '列兵', '2中队', '2排', '休假', '', '是', '30'],
        ['', '', '', '', '', '', '', ''], // all empty → skipped
        ['王五', '下士', '1中队', '3排', '训练', '', '否', ''],
      ]);

      final result = await repo.importPersonnel(filePath);

      expect(result.length, 2);
      expect(result[0].name, '李四');
      expect(result[1].name, '王五');
    });

    test('empty: empty file returns empty list', () async {
      final filePath = '$tempDir/test_import_empty.xlsx';
      _createTestExcel(filePath, rows: [
        ['姓名', '军衔', '中队', '排', '状态', '职责角色', '新兵', '缓训天数'],
      ]);

      final result = await repo.importPersonnel(filePath);

      expect(result, isEmpty);
    });

    test('status mapping: all 8 status labels map to correct enum', () async {
      final statusLabels = ['在岗', '休假', '请假', '外出', '轮休', '训练', '连值班员', '自定义'];
      final expectedEnums = [
        PersonnelStatus.active,
        PersonnelStatus.vacation,
        PersonnelStatus.leave,
        PersonnelStatus.out,
        PersonnelStatus.rotationalRest,
        PersonnelStatus.training,
        PersonnelStatus.companyDutyOfficer,
        PersonnelStatus.custom,
      ];

      final rows = <List<String>>[
        ['姓名', '军衔', '中队', '排', '状态', '职责角色', '新兵', '缓训天数'],
      ];
      for (var i = 0; i < statusLabels.length; i++) {
        rows.add(['测试$i', '列兵', '1中队', '1排', statusLabels[i], '', '否', '']);
      }
      final filePath = '$tempDir/test_status_mapping.xlsx';
      _createTestExcel(filePath, rows: rows);

      final result = await repo.importPersonnel(filePath);

      expect(result.length, 8);
      for (var i = 0; i < expectedEnums.length; i++) {
        expect(result[i].status, expectedEnums[i],
            reason: '${statusLabels[i]} should map to ${expectedEnums[i].name}');
      }
    });
  });

  group('exportPersonnel', () {
    test('exports personnel list to .xlsx file', () async {
      final filePath = '$tempDir/test_export.xlsx';
      final personnel = [
        Personnel(name: '赵六', rank: '中士', squad: '3中队', platoon: '1排',
            status: PersonnelStatus.active, dutyRoles: ['哨兵', '班长'],
            isNewRecruit: false),
        Personnel(name: '孙七', rank: '上等兵', squad: '1中队', platoon: '2排',
            status: PersonnelStatus.vacation, dutyRoles: ['巡逻'],
            isNewRecruit: true, recruitGraceDays: 15),
      ];

      await repo.exportPersonnel(personnel, filePath);

      expect(File(filePath).existsSync(), true);
      final bytes = File(filePath).readAsBytesSync();
      final excel = Excel.decodeBytes(bytes);
      final sheet = excel.tables.values.first;

      // Row 0: headers
      expect(sheet.rows[0][0]!.value.toString(), '姓名');
      expect(sheet.rows[0][1]!.value.toString(), '军衔');
      // Row 1: first personnel
      expect(sheet.rows[1][0]!.value.toString(), '赵六');
      expect(sheet.rows[1][1]!.value.toString(), '中士');
      expect(sheet.rows[1][4]!.value.toString(), '在岗');
      // Row 2: second personnel
      expect(sheet.rows[2][0]!.value.toString(), '孙七');
      expect(sheet.rows[2][6]!.value.toString(), '是');
      expect(sheet.rows[2][7]!.value.toString(), '15');
    });

    test('roundtrip: export then import preserves personnel info', () async {
      final exportPath = '$tempDir/test_roundtrip.xlsx';
      final original = [
        Personnel(name: '周八', rank: '列兵', squad: '1中队', platoon: '1排',
            status: PersonnelStatus.active, dutyRoles: ['哨兵'],
            isNewRecruit: false),
        Personnel(name: '吴九', rank: '下士', squad: '2中队', platoon: '3排',
            status: PersonnelStatus.leave, dutyRoles: ['哨兵', '巡逻', '班长'],
            isNewRecruit: true, recruitGraceDays: 60),
        Personnel(name: '郑十', rank: '上尉', squad: '3中队', platoon: '2排',
            status: PersonnelStatus.training, dutyRoles: [],
            isNewRecruit: false),
      ];

      await repo.exportPersonnel(original, exportPath);
      final imported = await repo.importPersonnel(exportPath);

      expect(imported.length, original.length);
      for (var i = 0; i < original.length; i++) {
        expect(imported[i].name, original[i].name);
        expect(imported[i].rank, original[i].rank);
        expect(imported[i].squad, original[i].squad);
        expect(imported[i].platoon, original[i].platoon);
        expect(imported[i].status, original[i].status);
        expect(imported[i].dutyRoles, original[i].dutyRoles);
        expect(imported[i].isNewRecruit, original[i].isNewRecruit);
        expect(imported[i].recruitGraceDays, original[i].recruitGraceDays);
      }
    });
  });

  group('exportStatistics', () {
    test('exports statistics map to .xlsx file', () async {
      final filePath = '$tempDir/test_stats.xlsx';
      final data = {
        '总人数': 120,
        '在岗人数': 95,
        '今日排班数': 32,
        '休假人数': 8,
        '统计日期': '2026-05-10',
      };

      await repo.exportStatistics(data, filePath);

      expect(File(filePath).existsSync(), true);
      final bytes = File(filePath).readAsBytesSync();
      final excel = Excel.decodeBytes(bytes);
      final sheet = excel.tables.values.first;

      // Check key-value pairs are in the sheet
      final allRows = <String, String>{};
      for (final row in sheet.rows) {
        if (row[0]?.value != null && row[1]?.value != null) {
          allRows[row[0]!.value.toString()] = row[1]!.value.toString();
        }
      }

      expect(allRows['统计项'], '值'); // header
      expect(allRows['总人数'], '120');
      expect(allRows['在岗人数'], '95');
      expect(allRows['今日排班数'], '32');
      expect(allRows['休假人数'], '8');
      expect(allRows['统计日期'], '2026-05-10');
    });
  });
}
