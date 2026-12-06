import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/failures.dart';
import '../../../domain/entities/custom_field.dart';
import '../../../domain/usecases/delete_custom_field.dart' as usecase_delete;
import '../../../domain/usecases/get_custom_fields.dart';
import '../../../domain/usecases/reorder_custom_fields.dart' as usecase_reorder;
import '../../../domain/usecases/save_custom_field.dart';
import 'custom_fields_event.dart';
import 'custom_fields_state.dart';

class CustomFieldsBloc extends Bloc<CustomFieldsEvent, CustomFieldsState> {
  CustomFieldsBloc({
    required this.getCustomFields,
    required this.saveCustomField,
    required this.deleteCustomFieldUseCase,
    required this.reorderCustomFieldsUseCase,
  }) : super(const CustomFieldsInitial()) {
    on<LoadCustomFields>(_onLoadCustomFields);
    on<AddCustomField>(_onAddCustomField);
    on<UpdateCustomField>(_onUpdateCustomField);
    on<DeleteCustomField>(_onDeleteCustomField);
    on<ReorderCustomFields>(_onReorderCustomFields);
  }

  final GetCustomFields getCustomFields;
  final SaveCustomField saveCustomField;
  final usecase_delete.DeleteCustomField deleteCustomFieldUseCase;
  final usecase_reorder.ReorderCustomFields reorderCustomFieldsUseCase;

  Future<void> _onLoadCustomFields(
    LoadCustomFields event,
    Emitter<CustomFieldsState> emit,
  ) async {
    emit(const CustomFieldsLoading());
    try {
      final fields = await getCustomFields();
      emit(CustomFieldsLoaded(fields));
    } on Failure catch (e) {
      emit(CustomFieldsFailure(e.message));
    } catch (_) {
      emit(const CustomFieldsFailure('Could not load custom fields.'));
    }
  }

  Future<void> _onAddCustomField(
    AddCustomField event,
    Emitter<CustomFieldsState> emit,
  ) async {
    try {
      final current = state;
      final nextOrder = current is CustomFieldsLoaded
          ? current.fields.length
          : (await getCustomFields()).length;
      final toSave = event.field.copyWith(
        sortOrder: nextOrder,
        createdAt: event.field.createdAt ?? DateTime.now(),
      );
      await saveCustomField(toSave);
      final fields = await getCustomFields();
      emit(CustomFieldsLoaded(fields));
    } on Failure catch (e) {
      emit(CustomFieldsFailure(e.message));
    } catch (_) {
      emit(const CustomFieldsFailure('Could not add the custom field.'));
    }
  }

  Future<void> _onUpdateCustomField(
    UpdateCustomField event,
    Emitter<CustomFieldsState> emit,
  ) async {
    try {
      await saveCustomField(event.field);
      final fields = await getCustomFields();
      emit(CustomFieldsLoaded(fields));
    } on Failure catch (e) {
      emit(CustomFieldsFailure(e.message));
    } catch (_) {
      emit(const CustomFieldsFailure('Could not update the custom field.'));
    }
  }

  Future<void> _onDeleteCustomField(
    DeleteCustomField event,
    Emitter<CustomFieldsState> emit,
  ) async {
    try {
      await deleteCustomFieldUseCase(event.id);
      final remaining = await getCustomFields();
      final reindexed = <CustomField>[
        for (var i = 0; i < remaining.length; i++)
          remaining[i].copyWith(sortOrder: i),
      ];
      if (reindexed.isNotEmpty) {
        await reorderCustomFieldsUseCase(reindexed);
      }
      emit(CustomFieldsLoaded(reindexed));
    } on Failure catch (e) {
      emit(CustomFieldsFailure(e.message));
    } catch (_) {
      emit(const CustomFieldsFailure('Could not delete the custom field.'));
    }
  }

  Future<void> _onReorderCustomFields(
    ReorderCustomFields event,
    Emitter<CustomFieldsState> emit,
  ) async {
    final current = state;
    if (current is! CustomFieldsLoaded) {
      return;
    }
    final list = List<CustomField>.of(current.fields);
    if (event.oldIndex < 0 ||
        event.oldIndex >= list.length ||
        event.newIndex < 0 ||
        event.newIndex > list.length) {
      return;
    }
    var targetIndex = event.newIndex;
    if (targetIndex > event.oldIndex) {
      targetIndex -= 1;
    }
    final moved = list.removeAt(event.oldIndex);
    list.insert(targetIndex, moved);

    final reindexed = <CustomField>[
      for (var i = 0; i < list.length; i++) list[i].copyWith(sortOrder: i),
    ];
    emit(CustomFieldsLoaded(reindexed));

    try {
      await reorderCustomFieldsUseCase(reindexed);
    } on Failure catch (e) {
      emit(CustomFieldsFailure(e.message));
    } catch (_) {
      emit(const CustomFieldsFailure('Could not reorder custom fields.'));
    }
  }
}
