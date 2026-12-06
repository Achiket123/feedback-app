import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../bloc/feedback/feedback_bloc.dart';
import '../bloc/feedback/feedback_event.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';

/// Screen 3 — a short title plus a detailed description of the bug or
/// issue the user encountered.
class BugDescriptionScreen extends StatefulWidget {
  const BugDescriptionScreen({super.key});

  @override
  State<BugDescriptionScreen> createState() => _BugDescriptionScreenState();
}

class _BugDescriptionScreenState extends State<BugDescriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    final draft = context.read<FeedbackBloc>().state.draft;
    _titleController = TextEditingController(text: draft.bugTitle);
    _descriptionController =
        TextEditingController(text: draft.bugDescription);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _continue() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    context.read<FeedbackBloc>().add(
          BugDescriptionSubmitted(
            title: _titleController.text,
            description: _descriptionController.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text('What went wrong?', style: AppTextStyles.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Describe the bug or issue in as much detail as you can.',
              style: AppTextStyles.body,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              controller: _titleController,
              label: 'Issue title',
              hint: 'e.g. App crashes on the checkout screen',
              validator: Validators.validateBugTitle,
              maxLength: 120,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _descriptionController,
              label: 'Detailed description',
              hint: 'What happened, what did you expect, and the steps to '
                  'reproduce it…',
              validator: Validators.validateBugDescription,
              maxLines: 6,
              maxLength: 2000,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.newline,
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(label: 'Continue', onPressed: _continue),
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              onPressed: () {
                context.read<FeedbackBloc>().add(
                      const PreviousStepRequested(),
                    );
              },
              child: const Text('Back'),
            ),
          ],
        ),
      ),
    );
  }
}
