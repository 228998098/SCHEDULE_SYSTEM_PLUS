import '../../domain/entities/custom_status_template.dart';
import '../../domain/repositories/custom_status_template_repository.dart';
import '../datasources/database_helper.dart';
import '../models/custom_status_template_model.dart';

class CustomStatusTemplateRepositoryImpl implements CustomStatusTemplateRepository {
  final DatabaseHelper _db;

  CustomStatusTemplateRepositoryImpl(this._db);

  @override
  Future<List<CustomStatusTemplate>> getAll() async {
    final rows = await _db.query('custom_status_templates', orderBy: 'created_at DESC');
    return rows.map(CustomStatusTemplateModel.fromMap).toList();
  }

  @override
  Future<CustomStatusTemplate?> getById(int id) async {
    final row = await _db.querySingle('custom_status_templates', where: 'id = ?', whereArgs: [id]);
    if (row == null) return null;
    return CustomStatusTemplateModel.fromMap(row);
  }

  @override
  Future<List<CustomStatusTemplate>> getEnabled() async {
    final rows = await _db.query('custom_status_templates',
        where: 'enabled = ?', whereArgs: [1], orderBy: 'created_at DESC');
    return rows.map(CustomStatusTemplateModel.fromMap).toList();
  }

  @override
  Future<CustomStatusTemplate> create(CustomStatusTemplate template) async {
    final map = CustomStatusTemplateModel.toMap(template);
    map['created_at'] = DateTime.now().toIso8601String();
    final id = await _db.insert('custom_status_templates', map);
    return template.copyWith(id: id);
  }

  @override
  Future<CustomStatusTemplate> update(CustomStatusTemplate template) async {
    final map = CustomStatusTemplateModel.toMap(template);
    map['updated_at'] = DateTime.now().toIso8601String();
    map.remove('created_at');
    await _db.update('custom_status_templates', map, 'id = ?', [template.id]);
    return template;
  }

  @override
  Future<void> delete(int id) async {
    await _db.delete('custom_status_templates', 'id = ?', [id]);
  }
}
