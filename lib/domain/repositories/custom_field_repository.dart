import '../entities/custom_field.dart';

abstract class CustomFieldRepository {
  Future<List<CustomField>> getCustomFields();

  Future<void> saveCustomField(CustomField field);

  Future<void> deleteCustomField(String id);

  Future<void> updateFieldOrder(List<CustomField> fields);
}
