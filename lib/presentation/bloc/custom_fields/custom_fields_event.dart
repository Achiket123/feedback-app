import 'package:equatable/equatable.dart';

import '../../../domain/entities/custom_field.dart';

abstract class CustomFieldsEvent extends Equatable {
  const CustomFieldsEvent();

  @override
  List<Object?> get props => <Object?>[];
}

class LoadCustomFields extends CustomFieldsEvent {
  const LoadCustomFields();
}

class AddCustomField extends CustomFieldsEvent {
  const AddCustomField(this.field);

  final CustomField field;

  @override
  List<Object?> get props => <Object?>[field];
}

class UpdateCustomField extends CustomFieldsEvent {
  const UpdateCustomField(this.field);

  final CustomField field;

  @override
  List<Object?> get props => <Object?>[field];
}

class DeleteCustomField extends CustomFieldsEvent {
  const DeleteCustomField(this.id);

  final String id;

  @override
  List<Object?> get props => <Object?>[id];
}

class ReorderCustomFields extends CustomFieldsEvent {
  const ReorderCustomFields({
    required this.oldIndex,
    required this.newIndex,
  });

  final int oldIndex;
  final int newIndex;

  @override
  List<Object?> get props => <Object?>[oldIndex, newIndex];
}
