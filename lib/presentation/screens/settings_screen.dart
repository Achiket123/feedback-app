import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/country_codes.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/custom_field.dart';
import '../bloc/custom_fields/custom_fields_bloc.dart';
import '../bloc/custom_fields/custom_fields_event.dart';
import '../bloc/custom_fields/custom_fields_state.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';

/// Settings screen where the device owner adds, edits, deletes and reorders
/// custom feedback fields. Built-in fields (name, email, contact) stay fixed
/// on the User Details screen.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<CustomFieldsBloc>().add(const LoadCustomFields());
  }

  Future<void> _openEditor({CustomField? existing}) async {
    final result = await showModalBottomSheet<CustomField>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.cardRadius),
        ),
      ),
      builder: (_) => _CustomFieldEditorSheet(existing: existing),
    );
    if (result == null || !mounted) {
      return;
    }
    if (existing == null) {
      context.read<CustomFieldsBloc>().add(AddCustomField(result));
    } else {
      context.read<CustomFieldsBloc>().add(UpdateCustomField(result));
    }
  }

  Future<void> _confirmDelete(CustomField field) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Remove field?'),
          content: Text(
            'Remove "${field.label}" from the feedback form? Existing saved '
            'entries will keep their recorded data.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );
    if (confirmed == true && mounted) {
      context.read<CustomFieldsBloc>().add(DeleteCustomField(field.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Form settings')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Text('Custom form fields', style: AppTextStyles.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              const Text(
                'Name, Email and Contact are built-in. Add, edit, remove or '
                'drag to reorder custom fields shown on the User Details screen.',
                style: AppTextStyles.body,
              ),
              const SizedBox(height: AppSpacing.md),
              _BuiltInFieldsBanner(),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: BlocConsumer<CustomFieldsBloc, CustomFieldsState>(
                  listener: (context, state) {
                    if (state is CustomFieldsFailure) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(state.message)),
                      );
                    }
                  },
                  builder: (context, state) {
                    if (state is CustomFieldsLoading ||
                        state is CustomFieldsInitial) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (state is CustomFieldsFailure) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(state.message, style: AppTextStyles.body),
                            const SizedBox(height: AppSpacing.md),
                            TextButton(
                              onPressed: () {
                                context
                                    .read<CustomFieldsBloc>()
                                    .add(const LoadCustomFields());
                              },
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      );
                    }
                    final fields = (state as CustomFieldsLoaded).fields;
                    if (fields.isEmpty) {
                      return const Center(
                        child: Text(
                          'No custom fields yet. Tap "Add custom field" below.',
                          style: AppTextStyles.body,
                          textAlign: TextAlign.center,
                        ),
                      );
                    }
                    return ReorderableListView.builder(
                      buildDefaultDragHandles: false,
                      itemCount: fields.length,
                      onReorder: (oldIndex, newIndex) {
                        context.read<CustomFieldsBloc>().add(
                              ReorderCustomFields(
                                oldIndex: oldIndex,
                                newIndex: newIndex,
                              ),
                            );
                      },
                      itemBuilder: (context, index) {
                        final field = fields[index];
                        return Padding(
                          key: ValueKey<String>(field.id),
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: _CustomFieldCard(
                            field: field,
                            index: index,
                            onEdit: () => _openEditor(existing: field),
                            onDelete: () => _confirmDelete(field),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(
                label: 'Add custom field',
                leading: const Icon(Icons.add, color: Colors.white),
                onPressed: () => _openEditor(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BuiltInFieldsBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
      ),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.lock_outline,
            size: 18,
            color: AppColors.primary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Built-in fields: Full name, Email address, Contact number',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.primaryDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomFieldCard extends StatelessWidget {
  const _CustomFieldCard({
    required this.field,
    required this.index,
    required this.onEdit,
    required this.onDelete,
  });

  final CustomField field;
  final int index;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  String _subtitle() {
    final req = field.required ? 'Required' : 'Optional';
    final base = '${field.type.displayName} • $req';
    if (field.type.supportsOptions && field.options.isNotEmpty) {
      return '$base • ${field.options.join(', ')}';
    }
    if (field.type == CustomFieldType.phone) {
      return '$base • Default ${field.defaultCountryCode}';
    }
    return base;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: AppTheme.cardDecoration,
      child: Row(
        children: <Widget>[
          ReorderableDragStartListener(
            index: index,
            child: const Padding(
              padding: EdgeInsets.all(AppSpacing.xs),
              child: Icon(Icons.drag_handle, color: AppColors.textMuted),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(field.label, style: AppTextStyles.sectionTitle),
                const SizedBox(height: 2),
                Text(
                  _subtitle(),
                  style: AppTextStyles.caption,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 20),
            tooltip: 'Edit field',
            onPressed: onEdit,
          ),
          if (!field.isBuiltIn)
            IconButton(
              icon: const Icon(
                Icons.delete_outline,
                size: 20,
                color: AppColors.error,
              ),
              tooltip: 'Remove field',
              onPressed: onDelete,
            ),
        ],
      ),
    );
  }
}

class _CustomFieldEditorSheet extends StatefulWidget {
  const _CustomFieldEditorSheet({this.existing});

  final CustomField? existing;

  @override
  State<_CustomFieldEditorSheet> createState() =>
      _CustomFieldEditorSheetState();
}

class _CustomFieldEditorSheetState extends State<_CustomFieldEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _labelController;
  late CustomFieldType _type;
  late bool _required;
  late String _defaultCountryCode;
  final List<TextEditingController> _optionControllers =
      <TextEditingController>[];
  String? _optionsError;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _labelController = TextEditingController(text: existing?.label ?? '');
    _type = existing?.type ?? CustomFieldType.text;
    _required = existing?.required ?? false;
    _defaultCountryCode = existing != null &&
            CountryCodes.containsDialCode(existing.defaultCountryCode)
        ? existing.defaultCountryCode
        : CountryCodes.defaultCode;
    final initialOptions = existing?.options ?? const <String>[];
    if (initialOptions.isNotEmpty) {
      for (final opt in initialOptions) {
        _optionControllers.add(TextEditingController(text: opt));
      }
    } else {
      _optionControllers.add(TextEditingController());
      _optionControllers.add(TextEditingController());
    }
  }

  @override
  void dispose() {
    _labelController.dispose();
    for (final controller in _optionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addOptionRow() {
    setState(() {
      _optionControllers.add(TextEditingController());
      _optionsError = null;
    });
  }

  void _removeOptionRow(int index) {
    setState(() {
      final controller = _optionControllers.removeAt(index);
      controller.dispose();
      _optionsError = null;
    });
  }

  void _save() {
    final validForm = _formKey.currentState?.validate() ?? false;
    var options = const <String>[];
    if (_type.supportsOptions) {
      options = _optionControllers
          .map((c) => c.text.trim())
          .where((value) => value.isNotEmpty)
          .toList(growable: false);
      if (options.isEmpty) {
        setState(() {
          _optionsError = 'Add at least one option.';
        });
        return;
      }
    }
    if (!validForm) {
      return;
    }

    final existing = widget.existing;
    final field = CustomField(
      id: existing?.id ?? 'field_${DateTime.now().microsecondsSinceEpoch}',
      label: _labelController.text.trim(),
      type: _type,
      required: _required,
      options: options,
      defaultCountryCode:
          _type == CustomFieldType.phone ? _defaultCountryCode : '+91',
      sortOrder: existing?.sortOrder ?? 0,
      isBuiltIn: existing?.isBuiltIn ?? false,
      createdAt: existing?.createdAt ?? DateTime.now(),
    );
    Navigator.of(context).pop(field);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg + bottomInset,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                widget.existing == null
                    ? 'Add custom field'
                    : 'Edit custom field',
                style: AppTextStyles.titleMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _labelController,
                label: 'Field label',
                hint: 'e.g. App version, Account phone, Severity',
                textCapitalization: TextCapitalization.sentences,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Field label is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              const Text('Field type', style: AppTextStyles.label),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<CustomFieldType>(
                value: _type,
                items: CustomFieldType.values
                    .map(
                      (type) => DropdownMenuItem<CustomFieldType>(
                        value: type,
                        child: Text(type.displayName),
                      ),
                    )
                    .toList(growable: false),
                onChanged: (value) {
                  if (value == null) {
                    return;
                  }
                  setState(() {
                    _type = value;
                    _optionsError = null;
                  });
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Required field', style: AppTextStyles.label),
                subtitle: const Text(
                  'User must answer before continuing',
                  style: AppTextStyles.caption,
                ),
                value: _required,
                onChanged: (value) => setState(() => _required = value),
              ),
              if (_type == CustomFieldType.phone) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                const Text('Default country code', style: AppTextStyles.label),
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<String>(
                  value: _defaultCountryCode,
                  items: CountryCodes.all
                      .map(
                        (entry) => DropdownMenuItem<String>(
                          value: entry.dialCode,
                          child: Text(entry.displayLabel),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _defaultCountryCode = value);
                    }
                  },
                ),
              ],
              if (_type.supportsOptions) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                const Text('Options', style: AppTextStyles.label),
                const SizedBox(height: AppSpacing.sm),
                for (var i = 0; i < _optionControllers.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: TextFormField(
                            controller: _optionControllers[i],
                            style: AppTextStyles.input,
                            decoration: InputDecoration(
                              hintText: 'Option ${i + 1}',
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        IconButton(
                          icon: const Icon(
                            Icons.remove_circle_outline,
                            color: AppColors.error,
                          ),
                          tooltip: 'Remove option',
                          onPressed: _optionControllers.length <= 1
                              ? null
                              : () => _removeOptionRow(i),
                        ),
                      ],
                    ),
                  ),
                if (_optionsError != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: Text(
                      _optionsError!,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _addOptionRow,
                    icon: const Icon(Icons.add),
                    label: const Text('Add option'),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: widget.existing == null ? 'Add field' : 'Save changes',
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
