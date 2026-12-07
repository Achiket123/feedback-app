import '../entities/custom_field.dart';
import '../repositories/custom_field_repository.dart';

class GetCustomFields {
  GetCustomFields(this._repository);

  final CustomFieldRepository _repository;

  Future<List<CustomField>> call() => _repository.getCustomFields();
}
