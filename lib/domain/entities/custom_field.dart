import 'package:equatable/equatable.dart';

/// Supported input types for owner-configured custom fields.
enum CustomFieldType {
  text,
  number,
  email,
  phone,
  checkbox,
  radio,
  dropdown,
  date;

  String get displayName {
    switch (this) {
      case CustomFieldType.text:
        return 'Text';
      case CustomFieldType.number:
        return 'Number';
      case CustomFieldType.email:
        return 'Email';
      case CustomFieldType.phone:
        return 'Phone';
      case CustomFieldType.checkbox:
        return 'Checkbox';
      case CustomFieldType.radio:
        return 'Radio buttons';
      case CustomFieldType.dropdown:
        return 'Dropdown';
      case CustomFieldType.date:
        return 'Date';
    }
  }

  bool get supportsOptions =>
      this == CustomFieldType.radio || this == CustomFieldType.dropdown;

  static CustomFieldType fromName(String value) {
    return CustomFieldType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => CustomFieldType.text,
    );
  }
}

/// Definition of a custom feedback form field configured by the device owner.
class CustomField extends Equatable {
  const CustomField({
    required this.id,
    required this.label,
    required this.type,
    this.required = false,
    this.options = const <String>[],
    this.defaultCountryCode = '+91',
    this.sortOrder = 0,
    this.isBuiltIn = false,
    this.createdAt,
  });

  final String id;
  final String label;
  final CustomFieldType type;
  final bool required;
  final List<String> options;
  final String defaultCountryCode;
  final int sortOrder;
  final bool isBuiltIn;
  final DateTime? createdAt;

  CustomField copyWith({
    String? id,
    String? label,
    CustomFieldType? type,
    bool? required,
    List<String>? options,
    String? defaultCountryCode,
    int? sortOrder,
    bool? isBuiltIn,
    DateTime? createdAt,
  }) {
    return CustomField(
      id: id ?? this.id,
      label: label ?? this.label,
      type: type ?? this.type,
      required: required ?? this.required,
      options: options ?? this.options,
      defaultCountryCode: defaultCountryCode ?? this.defaultCountryCode,
      sortOrder: sortOrder ?? this.sortOrder,
      isBuiltIn: isBuiltIn ?? this.isBuiltIn,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        label,
        type,
        required,
        options,
        defaultCountryCode,
        sortOrder,
        isBuiltIn,
        createdAt,
      ];
}

/// An answered custom field value associated with a saved [FeedbackEntry].
class CustomFieldValue extends Equatable {
  const CustomFieldValue({
    required this.fieldId,
    required this.value,
  });

  final String fieldId;
  final String value;

  @override
  List<Object?> get props => <Object?>[fieldId, value];
}
