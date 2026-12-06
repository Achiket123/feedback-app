import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../di/injection.dart';
import '../../domain/entities/custom_field.dart';
import '../../domain/entities/export_column.dart';
import '../../domain/entities/export_result.dart';
import '../../domain/entities/feedback_entry.dart';
import '../../services/biometric_service.dart';
import '../bloc/custom_fields/custom_fields_bloc.dart';
import '../bloc/custom_fields/custom_fields_event.dart';
import '../bloc/custom_fields/custom_fields_state.dart';
import '../bloc/feedback/feedback_bloc.dart';
import '../bloc/feedback/feedback_event.dart';
import '../bloc/feedback/feedback_state.dart';
import '../widgets/primary_button.dart';

/// Lists every saved feedback entry, lets the owner choose which columns to
/// include, and exports them to a CSV file in the Downloads folder after
/// biometric / device-credential authentication.
class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key});

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  final Set<String> _selectedColumnIds = <String>{
    for (final column in ExportColumn.builtInColumns) column.id,
  };
  bool _initializedCustomColumns = false;

  @override
  void initState() {
    super.initState();
    context.read<FeedbackBloc>().add(const LoadEntriesRequested());
    final customState = context.read<CustomFieldsBloc>().state;
    if (customState is CustomFieldsLoaded) {
      for (final field in customState.fields) {
        _selectedColumnIds.add(field.id);
      }
      _initializedCustomColumns = true;
    }
    context.read<CustomFieldsBloc>().add(const LoadCustomFields());
  }

  List<ExportColumn> _availableColumns(CustomFieldsState customState) {
    final customFields = customState is CustomFieldsLoaded
        ? customState.fields
        : const <CustomField>[];
    return <ExportColumn>[
      ...ExportColumn.builtInColumns,
      for (final field in customFields)
        ExportColumn(id: field.id, label: field.label),
    ];
  }

  void _selectAll(List<ExportColumn> columns) {
    setState(() {
      _selectedColumnIds
        ..clear()
        ..addAll(columns.map((c) => c.id));
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedColumnIds.clear();
    });
  }

  Future<void> _export(List<ExportColumn> availableColumns) async {
    if (_selectedColumnIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Select at least one field to export.'),
        ),
      );
      return;
    }

    final canAuth = await sl<BiometricService>().canAuthenticate;
    if (!mounted) {
      return;
    }
    if (!canAuth) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'This device has no biometric or lock-screen authentication '
            'set up, so export is unavailable.',
          ),
        ),
      );
      return;
    }
    final authenticated = await sl<BiometricService>().authenticate();
    if (!mounted) {
      return;
    }
    if (!authenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Authentication required to export.'),
        ),
      );
      return;
    }

    final orderedSelectedIds = availableColumns
        .where((column) => _selectedColumnIds.contains(column.id))
        .map((column) => column.id)
        .toList(growable: false);
    context.read<FeedbackBloc>().add(
          ExportRequested(selectedColumnIds: orderedSelectedIds),
        );
  }

  void _showExportedDialog(ExportResult result) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            result.hasUploadFailures
                ? 'Export ready (local media paths)'
                : 'Export ready',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Saved to:\n${result.filePath}'),
              if (result.uploadedMediaCount > 0 && !result.hasUploadFailures) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                Text(
                  '${result.uploadedMediaCount} media '
                  '${result.uploadedMediaCount == 1 ? 'file' : 'files'} '
                  'uploaded to Firebase Storage.',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.success,
                  ),
                ),
              ],
              if (result.hasUploadFailures) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.warningSoft,
                    borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
                    border: Border.all(
                      color: AppColors.warning.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    '${result.failedMediaCount} media '
                    '${result.failedMediaCount == 1 ? 'file was' : 'files were'} '
                    'not uploaded; the CSV uses local device paths instead.\n\n'
                    'Reason: ${result.uploadErrorMessages.join(' ')}',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: result.filePath));
                Navigator.of(dialogContext).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('File path copied.')),
                );
              },
              child: const Text('Copy path'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Done'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final customState = context.watch<CustomFieldsBloc>().state;
    final availableColumns = _availableColumns(customState);

    return Scaffold(
      appBar: AppBar(title: const Text('Export feedback')),
      body: BlocListener<CustomFieldsBloc, CustomFieldsState>(
        listener: (context, state) {
          if (state is CustomFieldsLoaded && !_initializedCustomColumns) {
            setState(() {
              for (final field in state.fields) {
                _selectedColumnIds.add(field.id);
              }
              _initializedCustomColumns = true;
            });
          }
        },
        child: BlocConsumer<FeedbackBloc, FeedbackState>(
          listener: (context, state) {
            if (state.status == FeedbackStatus.exported &&
                state.exportResult != null) {
              _showExportedDialog(state.exportResult!);
            } else if (state.status == FeedbackStatus.failure &&
                state.errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.errorMessage!)),
              );
            }
          },
          builder: (context, state) {
            final isLoading = state.status == FeedbackStatus.loadingEntries;
            final isUploading = state.status == FeedbackStatus.uploadingMedia;
            final isExporting = state.status == FeedbackStatus.exporting;
            final isBusy = isUploading || isExporting;
            final canExport = !isBusy &&
                state.entries.isNotEmpty &&
                _selectedColumnIds.isNotEmpty;
            final exportResult = state.exportResult;

            return SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.lg,
                        AppSpacing.lg,
                        AppSpacing.sm,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text(
                            '${state.entries.length} feedback '
                            '${state.entries.length == 1 ? 'entry' : 'entries'} saved',
                            style: AppTextStyles.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          const Text(
                            'Export uploads attached media to Firebase Storage '
                            'and writes a CSV file into the Downloads folder. '
                            'You will be asked for your fingerprint or device '
                            'password first.',
                            style: AppTextStyles.body,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          _ColumnSelectionCard(
                            columns: availableColumns,
                            selectedIds: _selectedColumnIds,
                            enabled: !isBusy,
                            onSelectAll: () => _selectAll(availableColumns),
                            onClear: _clearSelection,
                            onToggle: (id, checked) {
                              setState(() {
                                if (checked) {
                                  _selectedColumnIds.add(id);
                                } else {
                                  _selectedColumnIds.remove(id);
                                }
                              });
                            },
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          const Text(
                            'Saved entries',
                            style: AppTextStyles.sectionTitle,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          if (isLoading)
                            const Padding(
                              padding: EdgeInsets.all(AppSpacing.xl),
                              child: Center(
                                child: CircularProgressIndicator(),
                              ),
                            )
                          else if (state.entries.isEmpty)
                            const Padding(
                              padding: EdgeInsets.all(AppSpacing.xl),
                              child: Center(
                                child: Text(
                                  'No feedback collected yet.',
                                  style: AppTextStyles.body,
                                ),
                              ),
                            )
                          else
                            for (var i = 0;
                                i < state.entries.length;
                                i++) ...<Widget>[
                              _EntryCard(entry: state.entries[i]),
                              if (i < state.entries.length - 1)
                                const SizedBox(height: AppSpacing.sm),
                            ],
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        if (isUploading) ...<Widget>[
                          _UploadProgressCard(
                            completed: state.uploadCompleted,
                            total: state.uploadTotal,
                            progress: state.uploadProgress,
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ] else if (state.status == FeedbackStatus.exported &&
                            exportResult != null &&
                            exportResult.hasUploadFailures) ...<Widget>[
                          _UploadWarningBanner(result: exportResult),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        PrimaryButton(
                          label: isUploading
                              ? 'Uploading media...'
                              : 'Export as CSV',
                          isLoading: isBusy,
                          onPressed: canExport
                              ? () => _export(availableColumns)
                              : null,
                          leading: const Icon(
                            Icons.file_download_outlined,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ColumnSelectionCard extends StatelessWidget {
  const _ColumnSelectionCard({
    required this.columns,
    required this.selectedIds,
    required this.enabled,
    required this.onSelectAll,
    required this.onClear,
    required this.onToggle,
  });

  final List<ExportColumn> columns;
  final Set<String> selectedIds;
  final bool enabled;
  final VoidCallback onSelectAll;
  final VoidCallback onClear;
  final void Function(String id, bool checked) onToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Expanded(
                child: Text(
                  'Fields to export',
                  style: AppTextStyles.sectionTitle,
                ),
              ),
              TextButton(
                onPressed: enabled ? onSelectAll : null,
                child: const Text('Select all'),
              ),
              TextButton(
                onPressed: enabled ? onClear : null,
                child: const Text('Clear'),
              ),
            ],
          ),
          if (selectedIds.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Text(
                'Select at least one field to enable export.',
                style: AppTextStyles.caption.copyWith(color: AppColors.error),
              ),
            ),
          for (final column in columns)
            CheckboxListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(column.label, style: AppTextStyles.input),
              value: selectedIds.contains(column.id),
              onChanged: enabled
                  ? (checked) => onToggle(column.id, checked == true)
                  : null,
            ),
        ],
      ),
    );
  }
}

class _UploadProgressCard extends StatelessWidget {
  const _UploadProgressCard({
    required this.completed,
    required this.total,
    required this.progress,
  });

  final int completed;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final percent = (progress * 100).round();
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.cloud_upload_outlined,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  total > 0
                      ? 'Uploading media... ($completed of $total)'
                      : 'Uploading media...',
                  style: AppTextStyles.label,
                ),
              ),
              if (total > 0)
                Text(
                  '$percent%',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: total > 0 ? progress : null,
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
}

class _UploadWarningBanner extends StatelessWidget {
  const _UploadWarningBanner({required this.result});

  final ExportResult result;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.warningSoft,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(
            Icons.warning_amber_rounded,
            size: 20,
            color: AppColors.warning,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'CSV exported with local paths: ${result.failedMediaCount} media '
              '${result.failedMediaCount == 1 ? 'file' : 'files'} could not '
              'be uploaded (${result.uploadErrorMessages.join(' ')}).',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({required this.entry});

  final FeedbackEntry entry;

  static const List<String> _months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  String _formatDate(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '${date.day} ${_months[date.month - 1]} ${date.year}, '
        '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(entry.bugTitle, style: AppTextStyles.sectionTitle),
              ),
              if (entry.media.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${entry.media.length} file(s)',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${entry.userName} • ${entry.userEmail}',
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            entry.bugDescription,
            style: AppTextStyles.body,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            _formatDate(entry.createdAt),
            style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
