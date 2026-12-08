import '../../core/errors/failures.dart';
import '../../domain/entities/custom_field.dart';
import '../../domain/repositories/custom_field_repository.dart';
import '../datasources/custom_field_local_datasource.dart';
import '../models/custom_field_model.dart';

class CustomFieldRepositoryImpl implements CustomFieldRepository {
  CustomFieldRepositoryImpl(this._dataSource);

  final CustomFieldLocalDataSource _dataSource;

  @override
  Future<List<CustomField>> getCustomFields() async {
    try {
      return await _dataSource.getCustomFields();
    } catch (e) {
      throw DatabaseFailure('Could not load custom fields: $e');
    }
  }

  @override
  Future<void> saveCustomField(CustomField field) async {
    try {
      await _dataSource.saveCustomField(CustomFieldModel.fromEntity(field));
    } catch (e) {
      throw DatabaseFailure('Could not save custom field: $e');
    }
  }

  @override
  Future<void> deleteCustomField(String id) async {
    try {
      await _dataSource.deleteCustomField(id);
    } catch (e) {
      throw DatabaseFailure('Could not delete custom field: $e');
    }
  }

  @override
  Future<void> updateFieldOrder(List<CustomField> fields) async {
    try {
      final models = fields
          .map(CustomFieldModel.fromEntity)
          .toList(growable: false);
      await _dataSource.updateFieldOrder(models);
    } catch (e) {
      throw DatabaseFailure('Could not reorder custom fields: $e');
    }
  }
}
