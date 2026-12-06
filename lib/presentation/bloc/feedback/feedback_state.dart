import 'package:equatable/equatable.dart';

import '../../../domain/entities/export_result.dart';
import '../../../domain/entities/feedback_entry.dart';
import 'feedback_draft.dart';

enum FeedbackStatus {
  initial,
  saving,
  saved,
  failure,
  loadingEntries,
  entriesLoaded,
  uploadingMedia,
  exporting,
  exported,
}

/// Steps: 0 = User Details, 1 = Bug Description, 2 = Media Collection,
/// 3 = Thank You.
class FeedbackState extends Equatable {
  const FeedbackState({
    this.step = 0,
    this.draft = const FeedbackDraft(),
    this.status = FeedbackStatus.initial,
    this.errorMessage,
    this.exportedFilePath,
    this.exportResult,
    this.uploadCompleted = 0,
    this.uploadTotal = 0,
    this.uploadProgress = 0.0,
    this.entries = const <FeedbackEntry>[],
  });

  final int step;
  final FeedbackDraft draft;
  final FeedbackStatus status;
  final String? errorMessage;
  final String? exportedFilePath;
  final ExportResult? exportResult;
  final int uploadCompleted;
  final int uploadTotal;
  final double uploadProgress;
  final List<FeedbackEntry> entries;

  FeedbackState copyWith({
    int? step,
    FeedbackDraft? draft,
    FeedbackStatus? status,
    String? errorMessage,
    bool clearError = false,
    String? exportedFilePath,
    ExportResult? exportResult,
    bool clearExportPath = false,
    int? uploadCompleted,
    int? uploadTotal,
    double? uploadProgress,
    List<FeedbackEntry>? entries,
  }) {
    return FeedbackState(
      step: step ?? this.step,
      draft: draft ?? this.draft,
      status: status ?? this.status,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      exportedFilePath:
          clearExportPath ? null : exportedFilePath ?? this.exportedFilePath,
      exportResult:
          clearExportPath ? null : exportResult ?? this.exportResult,
      uploadCompleted: uploadCompleted ?? this.uploadCompleted,
      uploadTotal: uploadTotal ?? this.uploadTotal,
      uploadProgress: uploadProgress ?? this.uploadProgress,
      entries: entries ?? this.entries,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        step,
        draft,
        status,
        errorMessage,
        exportedFilePath,
        exportResult,
        uploadCompleted,
        uploadTotal,
        uploadProgress,
        entries,
      ];
}
