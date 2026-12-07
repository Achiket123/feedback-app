import '../entities/custom_field.dart';
import '../repositories/custom_field_repository.dart';

class ReorderCustomFields {
  ReorderCustomFields(this._repository);

  final CustomFieldRepository _repository;

  Future<void> call(List<CustomField> fields) =>
      _repository.updateFieldOrder(fields);
}
