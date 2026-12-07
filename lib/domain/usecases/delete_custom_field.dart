import '../repositories/custom_field_repository.dart';

class DeleteCustomField {
  DeleteCustomField(this._repository);

  final CustomFieldRepository _repository;

  Future<void> call(String id) => _repository.deleteCustomField(id);
}
