import '../entities/custom_field.dart';
import '../repositories/custom_field_repository.dart';

class SaveCustomField {
  SaveCustomField(this._repository);

  final CustomFieldRepository _repository;

  Future<void> call(CustomField field) => _repository.saveCustomField(field);
}
