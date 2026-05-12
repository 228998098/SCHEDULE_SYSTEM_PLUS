import '../entities/custom_status_template.dart';

abstract class CustomStatusTemplateRepository {
  Future<List<CustomStatusTemplate>> getAll();
  Future<CustomStatusTemplate?> getById(int id);
  Future<List<CustomStatusTemplate>> getEnabled();
  Future<CustomStatusTemplate> create(CustomStatusTemplate template);
  Future<CustomStatusTemplate> update(CustomStatusTemplate template);
  Future<void> delete(int id);
}
