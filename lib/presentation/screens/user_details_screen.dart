import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/country_codes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../domain/entities/custom_field.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_state.dart';
import '../bloc/custom_fields/custom_fields_bloc.dart';
import '../bloc/custom_fields/custom_fields_event.dart';
import '../bloc/custom_fields/custom_fields_state.dart';
import '../bloc/feedback/feedback_bloc.dart';
import '../bloc/feedback/feedback_event.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';

/// Screen 2 — details of the user giving the feedback (built-in name, email,
/// optional contact number, plus owner-configured custom fields).
class UserDetailsScreen extends StatefulWidget {
  const UserDetailsScreen({super.key});

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _contactController;

  late Map<String, String> _customValues;
  final Map<String, TextEditingController> _textControllers =
      <String, TextEditingController>{};
  final Map<String, TextEditingController> _phoneControllers =
      <String, TextEditingController>{};
  final Map<String, String> _phoneCountryCodes = <String, String>{};

  @override
  void initState() {
    super.initState();
    final draft = context.read<FeedbackBloc>().state.draft;
    _nameController = TextEditingController(text: draft.userName);
    _emailController = TextEditingController(text: draft.userEmail);
    _contactController = TextEditingController(text: draft.userContact);
    _customValues = Map<String, String>.of(draft.customValues);
    context.read<CustomFieldsBloc>().add(const LoadCustomFields());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _contactController.dispose();
    for (final controller in _textControllers.values) {
      controller.dispose();
    }
    for (final controller in _phoneControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _controllerForField(CustomField field) {
    return _textControllers.putIfAbsent(
      field.id,
      () => TextEditingController(text: _customValues[field.id] ?? ''),
    );
  }

  TextEditingController _phoneControllerForField(CustomField field) {
    return _phoneControllers.putIfAbsent(field.id, () {
      final raw = _customValues[field.id] ?? '';
      final parsed = _splitPhoneValue(raw, fallbackCode: field.defaultCountryCode);
      _phoneCountryCodes.putIfAbsent(field.id, () => parsed.$1);
      return TextEditingController(text: parsed.$2);
    });
  }

  String _countryCodeForField(CustomField field) {
    return _phoneCountryCodes.putIfAbsent(field.id, () {
      final raw = _customValues[field.id] ?? '';
      final parsed = _splitPhoneValue(raw, fallbackCode: field.defaultCountryCode);
      return parsed.$1;
    });
  }

  (String, String) _splitPhoneValue(
    String raw, {
    required String fallbackCode,
  }) {
    final defaultCode = CountryCodes.containsDialCode(fallbackCode)
        ? fallbackCode
        : CountryCodes.defaultCode;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return (defaultCode, '');
    }
    final spaceIndex = trimmed.indexOf(' ');
    if (spaceIndex > 0) {
      final code = trimmed.substring(0, spaceIndex);
      if (CountryCodes.containsDialCode(code)) {
        return (code, trimmed.substring(spaceIndex + 1).trim());
      }
    }
    return (defaultCode, trimmed);
  }

  void _setCustomValue(String fieldId, String value) {
    _customValues[fieldId] = value;
    context.read<FeedbackBloc>().add(
          CustomFieldValueChanged(fieldId: fieldId, value: value),
        );
  }

  Future<void> _pickDate(
    CustomField field,
    TextEditingController controller,
  ) async {
    final now = DateTime.now();
    final existing = DateTime.tryParse(controller.text.trim());
    final picked = await showDatePicker(
      context: context,
      initialDate: existing ?? now,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) {
      return;
    }
    final formatted =
        '${picked.year.toString().padLeft(4, '0')}-'
        '${picked.month.toString().padLeft(2, '0')}-'
        '${picked.day.toString().padLeft(2, '0')}';
    controller.text = formatted;
    _setCustomValue(field.id, formatted);
  }

  void _continue(List<CustomField> activeFields) {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final activeValues = <String, String>{};
    for (final field in activeFields) {
      switch (field.type) {
        case CustomFieldType.text:
        case CustomFieldType.number:
        case CustomFieldType.email:
        case CustomFieldType.date:
          final val = _controllerForField(field).text.trim();
          if (val.isNotEmpty) {
            activeValues[field.id] = val;
          }
        case CustomFieldType.phone:
          final number = _phoneControllerForField(field).text.trim();
          if (number.isNotEmpty) {
            final code = _countryCodeForField(field);
            activeValues[field.id] = '$code $number';
          }
        case CustomFieldType.checkbox:
          final val = _customValues[field.id];
          if (val != null && val.isNotEmpty) {
            activeValues[field.id] = val;
          }
        case CustomFieldType.radio:
        case CustomFieldType.dropdown:
          final val = _customValues[field.id]?.trim() ?? '';
          if (val.isNotEmpty && field.options.contains(val)) {
            activeValues[field.id] = val;
          }
      }
    }
    context.read<FeedbackBloc>().add(
          UserDetailsSubmitted(
            name: _nameController.text,
            email: _emailController.text,
            contact: _contactController.text,
            customValues: activeValues,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final ownerEmail =
        authState is AuthAuthenticated ? authState.user.email : '';
    final customFieldsState = context.watch<CustomFieldsBloc>().state;
    final customFields = customFieldsState is CustomFieldsLoaded
        ? customFieldsState.fields
        : const <CustomField>[];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text('Who is giving feedback?', style: AppTextStyles.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'These details identify the user in the exported report.',
              style: AppTextStyles.body,
            ),
            const SizedBox(height: AppSpacing.lg),
            if (ownerEmail.isNotEmpty)
              Container(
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
                      Icons.verified_user_outlined,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Collecting as $ownerEmail',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (ownerEmail.isNotEmpty) const SizedBox(height: AppSpacing.lg),
            AppTextField(
              controller: _nameController,
              label: 'Full name',
              hint: 'e.g. Priya Sharma',
              validator: Validators.validateName,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _emailController,
              label: 'Email address',
              hint: 'e.g. priya@example.com',
              validator: Validators.validateEmail,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _contactController,
              label: 'Contact number (optional)',
              hint: 'e.g. +91 98765 43210',
              validator: Validators.validatePhone,
              keyboardType: TextInputType.phone,
              textInputAction: customFields.isEmpty
                  ? TextInputAction.done
                  : TextInputAction.next,
            ),
            if (customFieldsState is CustomFieldsLoading) ...<Widget>[
              const SizedBox(height: AppSpacing.lg),
              const Center(child: CircularProgressIndicator()),
            ] else if (customFields.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.lg),
              const Text('Additional details', style: AppTextStyles.sectionTitle),
              const SizedBox(height: AppSpacing.md),
              for (var i = 0; i < customFields.length; i++) ...<Widget>[
                KeyedSubtree(
                  key: ValueKey<String>(
                    '${customFields[i].id}_${customFields[i].type.name}_'
                    '${customFields[i].required}_'
                    '${customFields[i].options.join('|')}',
                  ),
                  child: _buildCustomField(customFields[i]),
                ),
                if (i < customFields.length - 1)
                  const SizedBox(height: AppSpacing.md),
              ],
            ],
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: 'Continue',
              onPressed: () => _continue(customFields),
            ),
          ],
        ),
      ),
    );
  }

  String _fieldLabel(CustomField field) =>
      field.required ? '${field.label} *' : field.label;

  Widget _buildCustomField(CustomField field) {
    switch (field.type) {
      case CustomFieldType.text:
      case CustomFieldType.number:
      case CustomFieldType.email:
        return _buildTextLikeField(field);
      case CustomFieldType.phone:
        return _buildPhoneField(field);
      case CustomFieldType.checkbox:
        return _buildCheckboxField(field);
      case CustomFieldType.radio:
        return _buildRadioField(field);
      case CustomFieldType.dropdown:
        return _buildDropdownField(field);
      case CustomFieldType.date:
        return _buildDateField(field);
    }
  }

  Widget _buildTextLikeField(CustomField field) {
    final controller = _controllerForField(field);
    final keyboardType = switch (field.type) {
      CustomFieldType.number => TextInputType.number,
      CustomFieldType.email => TextInputType.emailAddress,
      _ => TextInputType.text,
    };

    return AppTextField(
      controller: controller,
      label: _fieldLabel(field),
      keyboardType: keyboardType,
      textInputAction: TextInputAction.next,
      onChanged: (value) => _setCustomValue(field.id, value),
      validator: (value) {
        final trimmed = value?.trim() ?? '';
        if (field.required && trimmed.isEmpty) {
          return '${field.label} is required';
        }
        if (trimmed.isEmpty) {
          return null;
        }
        if (field.type == CustomFieldType.email) {
          return Validators.validateEmail(trimmed);
        }
        if (field.type == CustomFieldType.number &&
            num.tryParse(trimmed) == null) {
          return 'Please enter a valid number';
        }
        return null;
      },
    );
  }

  Widget _buildPhoneField(CustomField field) {
    final controller = _phoneControllerForField(field);
    final dialCode = _countryCodeForField(field);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(_fieldLabel(field), style: AppTextStyles.label),
        const SizedBox(height: AppSpacing.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              width: 112,
              child: DropdownButtonFormField<String>(
                value: dialCode,
                isExpanded: true,
                selectedItemBuilder: (context) {
                  return CountryCodes.all
                      .map((entry) => Text(entry.dialCode, style: AppTextStyles.input))
                      .toList(growable: false);
                },
                items: CountryCodes.all
                    .map(
                      (entry) => DropdownMenuItem<String>(
                        value: entry.dialCode,
                        child: Text(
                          entry.displayLabel,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(growable: false),
                onChanged: (selected) {
                  if (selected == null) {
                    return;
                  }
                  setState(() {
                    _phoneCountryCodes[field.id] = selected;
                  });
                  final numText = controller.text.trim();
                  _setCustomValue(
                    field.id,
                    numText.isEmpty ? '' : '$selected $numText',
                  );
                },
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: TextFormField(
                controller: controller,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                style: AppTextStyles.input,
                decoration: const InputDecoration(hintText: 'Phone number'),
                onChanged: (value) {
                  final trimmed = value.trim();
                  final code = _phoneCountryCodes[field.id] ?? dialCode;
                  _setCustomValue(
                    field.id,
                    trimmed.isEmpty ? '' : '$code $trimmed',
                  );
                },
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (field.required && trimmed.isEmpty) {
                    return '${field.label} is required';
                  }
                  if (trimmed.isEmpty) {
                    return null;
                  }
                  final digits = trimmed.replaceAll(RegExp(r'\D'), '');
                  if (digits.length < 5 || digits.length > 15) {
                    return 'Enter a valid phone number';
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCheckboxField(CustomField field) {
    final initialChecked = _customValues[field.id] == 'Yes';
    return FormField<bool>(
      initialValue: initialChecked,
      validator: (checked) {
        if (field.required && checked != true) {
          return '${field.label} must be checked';
        }
        return null;
      },
      builder: (formState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              decoration: BoxDecoration(
                color: AppColors.inputFill,
                borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
                border: formState.hasError
                    ? Border.all(color: AppColors.error, width: 1.2)
                    : null,
              ),
              child: CheckboxListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(_fieldLabel(field), style: AppTextStyles.input),
                value: formState.value ?? false,
                onChanged: (checked) {
                  final next = checked == true;
                  formState.didChange(next);
                  _setCustomValue(field.id, next ? 'Yes' : 'No');
                },
              ),
            ),
            if (formState.hasError)
              Padding(
                padding: const EdgeInsets.only(
                  left: AppSpacing.md,
                  top: AppSpacing.xs,
                ),
                child: Text(
                  formState.errorText!,
                  style: AppTextStyles.caption.copyWith(color: AppColors.error),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildRadioField(CustomField field) {
    final stored = _customValues[field.id];
    final initial = field.options.contains(stored) ? stored : null;
    return FormField<String>(
      initialValue: initial,
      validator: (value) {
        if (field.required && (value == null || value.isEmpty)) {
          return 'Please select ${field.label}';
        }
        return null;
      },
      builder: (formState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(_fieldLabel(field), style: AppTextStyles.label),
            const SizedBox(height: AppSpacing.xs),
            Container(
              decoration: BoxDecoration(
                color: AppColors.inputFill,
                borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
                border: formState.hasError
                    ? Border.all(color: AppColors.error, width: 1.2)
                    : null,
              ),
              child: Column(
                children: field.options
                    .map(
                      (option) => RadioListTile<String>(
                        dense: true,
                        title: Text(option, style: AppTextStyles.input),
                        value: option,
                        groupValue: formState.value,
                        onChanged: (selected) {
                          if (selected == null) {
                            return;
                          }
                          formState.didChange(selected);
                          _setCustomValue(field.id, selected);
                        },
                      ),
                    )
                    .toList(growable: false),
              ),
            ),
            if (formState.hasError)
              Padding(
                padding: const EdgeInsets.only(
                  left: AppSpacing.md,
                  top: AppSpacing.xs,
                ),
                child: Text(
                  formState.errorText!,
                  style: AppTextStyles.caption.copyWith(color: AppColors.error),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildDropdownField(CustomField field) {
    final stored = _customValues[field.id];
    final selectedValue = field.options.contains(stored) ? stored : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(_fieldLabel(field), style: AppTextStyles.label),
        const SizedBox(height: AppSpacing.sm),
        DropdownButtonFormField<String>(
          value: selectedValue,
          hint: Text('Select ${field.label}'),
          items: field.options
              .map(
                (option) => DropdownMenuItem<String>(
                  value: option,
                  child: Text(option),
                ),
              )
              .toList(growable: false),
          onChanged: (value) {
            _setCustomValue(field.id, value ?? '');
          },
          validator: (value) {
            if (field.required && (value == null || value.isEmpty)) {
              return 'Please select ${field.label}';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildDateField(CustomField field) {
    final controller = _controllerForField(field);
    return AppTextField(
      controller: controller,
      label: _fieldLabel(field),
      hint: 'YYYY-MM-DD',
      readOnly: true,
      suffixIcon: const Icon(Icons.calendar_today_outlined, size: 20),
      onTap: () => _pickDate(field, controller),
      validator: (value) {
        if (field.required && (value == null || value.trim().isEmpty)) {
          return 'Please select ${field.label}';
        }
        return null;
      },
    );
  }
}
