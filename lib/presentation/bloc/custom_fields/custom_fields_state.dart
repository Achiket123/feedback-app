import 'package:equatable/equatable.dart';

import '../../../domain/entities/custom_field.dart';

abstract class CustomFieldsState extends Equatable {
  const CustomFieldsState();

  @override
  List<Object?> get props => <Object?>[];
}

class CustomFieldsInitial extends CustomFieldsState {
  const CustomFieldsInitial();
}

class CustomFieldsLoading extends CustomFieldsState {
  const CustomFieldsLoading();
}

class CustomFieldsLoaded extends CustomFieldsState {
  const CustomFieldsLoaded(this.fields);

  final List<CustomField> fields;

  @override
  List<Object?> get props => <Object?>[fields];
}

class CustomFieldsFailure extends CustomFieldsState {
  const CustomFieldsFailure(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
