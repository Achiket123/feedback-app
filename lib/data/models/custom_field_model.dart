import 'dart:convert';

import '../../domain/entities/custom_field.dart';

class CustomFieldModel extends CustomField {
  const CustomFieldModel({
    required super.id,
    required super.label,
    required super.type,
    super.required = false,
    super.options = const <String>[],
    super.defaultCountryCode = '+91',
    super.sortOrder = 0,
    super.isBuiltIn = false,
    super.createdAt,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'label': label,
      'type': type.name,
      'required': required ? 1 : 0,
      'options': jsonEncode(options),
      'default_country_code': defaultCountryCode,
      'sort_order': sortOrder,
      'is_built_in': isBuiltIn ? 1 : 0,
      'created_at': (createdAt ?? DateTime.now()).millisecondsSinceEpoch,
    };
  }

  factory CustomFieldModel.fromMap(Map<String, dynamic> map) {
    final rawOptions = map['options'] as String? ?? '[]';
    final decoded = jsonDecode(rawOptions);
    final options = decoded is List
        ? decoded.map((item) => item.toString()).toList(growable: false)
        : const <String>[];

    return CustomFieldModel(
      id: map['id'] as String,
      label: map['label'] as String,
      type: CustomFieldType.fromName(map['type'] as String),
      required: (map['required'] as int) == 1,
      options: options,
      defaultCountryCode: map['default_country_code'] as String? ?? '+91',
      sortOrder: map['sort_order'] as int? ?? 0,
      isBuiltIn: (map['is_built_in'] as int? ?? 0) == 1,
      createdAt:
          DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    );
  }

  factory CustomFieldModel.fromEntity(CustomField entity) {
    return CustomFieldModel(
      id: entity.id,
      label: entity.label,
      type: entity.type,
      required: entity.required,
      options: entity.options,
      defaultCountryCode: entity.defaultCountryCode,
      sortOrder: entity.sortOrder,
      isBuiltIn: entity.isBuiltIn,
      createdAt: entity.createdAt,
    );
  }
}
