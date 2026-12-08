import '../../domain/entities/custom_field.dart';

class CustomFieldValueModel extends CustomFieldValue {
  const CustomFieldValueModel({
    required super.fieldId,
    required super.value,
  });

  Map<String, dynamic> toMap(String feedbackId) {
    return <String, dynamic>{
      'id': '${feedbackId}_$fieldId',
      'feedback_id': feedbackId,
      'field_id': fieldId,
      'value': value,
    };
  }

  factory CustomFieldValueModel.fromMap(Map<String, dynamic> map) {
    return CustomFieldValueModel(
      fieldId: map['field_id'] as String,
      value: map['value'] as String,
    );
  }

  factory CustomFieldValueModel.fromEntity(CustomFieldValue entity) {
    return CustomFieldValueModel(
      fieldId: entity.fieldId,
      value: entity.value,
    );
  }
}
