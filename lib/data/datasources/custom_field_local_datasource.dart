import '../models/custom_field_model.dart';

abstract class CustomFieldLocalDataSource {
  Future<List<CustomFieldModel>> getCustomFields();

  Future<void> saveCustomField(CustomFieldModel field);

  Future<void> deleteCustomField(String id);

  Future<void> updateFieldOrder(List<CustomFieldModel> fields);
}
