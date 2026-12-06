import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/failures.dart';
import '../../../domain/entities/custom_field.dart';
import '../../../domain/entities/feedback_entry.dart';
import '../../../domain/entities/media_attachment.dart';
import '../../../domain/repositories/auth_repository.dart';
import '../../../domain/usecases/export_feedback_csv.dart';
import '../../../domain/usecases/get_all_feedback.dart';
import '../../../domain/usecases/submit_feedback.dart';
import '../../../services/device_info_service.dart';
import 'feedback_draft.dart';
import 'feedback_event.dart';
import 'feedback_state.dart';

class FeedbackBloc extends Bloc<FeedbackEvent, FeedbackState> {
  FeedbackBloc({
    required this.submitFeedback,
    required this.getAllFeedback,
    required this.exportFeedbackCsv,
    required this.authRepository,
    required this.deviceInfoService,
  }) : super(const FeedbackState()) {
    on<CustomFieldValueChanged>(_onCustomFieldValueChanged);
    on<UserDetailsSubmitted>(_onUserDetailsSubmitted);
    on<BugDescriptionSubmitted>(_onBugDescriptionSubmitted);
    on<MediaAdded>(_onMediaAdded);
    on<MediaRemoved>(_onMediaRemoved);
    on<PreviousStepRequested>(_onPreviousStepRequested);
    on<FeedbackSubmitted>(_onFeedbackSubmitted);
    on<FeedbackReset>(_onFeedbackReset);
    on<LoadEntriesRequested>(_onLoadEntriesRequested);
    on<ExportRequested>(_onExportRequested);
  }

  final SubmitFeedback submitFeedback;
  final GetAllFeedback getAllFeedback;
  final ExportFeedbackCsv exportFeedbackCsv;
  final AuthRepository authRepository;
  final DeviceInfoService deviceInfoService;

  void _onCustomFieldValueChanged(
    CustomFieldValueChanged event,
    Emitter<FeedbackState> emit,
  ) {
    final updated = Map<String, String>.of(state.draft.customValues);
    if (event.value.isEmpty) {
      updated.remove(event.fieldId);
    } else {
      updated[event.fieldId] = event.value;
    }
    emit(
      state.copyWith(
        draft: state.draft.copyWith(
          customValues: Map<String, String>.unmodifiable(updated),
        ),
      ),
    );
  }

  void _onUserDetailsSubmitted(
    UserDetailsSubmitted event,
    Emitter<FeedbackState> emit,
  ) {
    final cleanedCustomValues = <String, String>{};
    for (final entry in event.customValues.entries) {
      final trimmed = entry.value.trim();
      if (trimmed.isNotEmpty) {
        cleanedCustomValues[entry.key] = trimmed;
      }
    }
    emit(
      state.copyWith(
        draft: state.draft.copyWith(
          userName: event.name.trim(),
          userEmail: event.email.trim(),
          userContact: event.contact.trim(),
          customValues: Map<String, String>.unmodifiable(cleanedCustomValues),
        ),
        step: 1,
        clearError: true,
      ),
    );
  }

  void _onBugDescriptionSubmitted(
    BugDescriptionSubmitted event,
    Emitter<FeedbackState> emit,
  ) {
    emit(
      state.copyWith(
        draft: state.draft.copyWith(
          bugTitle: event.title.trim(),
          bugDescription: event.description.trim(),
        ),
        step: 2,
        clearError: true,
      ),
    );
  }

  void _onMediaAdded(MediaAdded event, Emitter<FeedbackState> emit) {
    final media = List<MediaDraft>.of(state.draft.media)
      ..add(MediaDraft(path: event.path, type: event.type));
    emit(state.copyWith(draft: state.draft.copyWith(media: media)));
  }

  void _onMediaRemoved(MediaRemoved event, Emitter<FeedbackState> emit) {
    final media = state.draft.media
        .where((m) => m.path != event.path)
        .toList(growable: false);
    emit(state.copyWith(draft: state.draft.copyWith(media: media)));
  }

  void _onPreviousStepRequested(
    PreviousStepRequested event,
    Emitter<FeedbackState> emit,
  ) {
    if (state.step > 0 && state.step < 3) {
      emit(state.copyWith(step: state.step - 1));
    }
  }

  Future<void> _onFeedbackSubmitted(
    FeedbackSubmitted event,
    Emitter<FeedbackState> emit,
  ) async {
    final owner = authRepository.currentUser;
    if (owner == null) {
      emit(
        state.copyWith(
          status: FeedbackStatus.failure,
          errorMessage: 'Your session expired. Please sign in again.',
        ),
      );
      return;
    }
    emit(state.copyWith(status: FeedbackStatus.saving, clearError: true));
    try {
      final deviceInfo = await deviceInfoService.getDeviceDescription();
      final now = DateTime.now();
      final entryId = now.millisecondsSinceEpoch.toString();
      final entry = FeedbackEntry(
        id: entryId,
        ownerId: owner.uid,
        ownerEmail: owner.email,
        userName: state.draft.userName,
        userEmail: state.draft.userEmail,
        userContact: state.draft.userContact,
        bugTitle: state.draft.bugTitle,
        bugDescription: state.draft.bugDescription,
        deviceInfo: deviceInfo,
        createdAt: now,
        media: <MediaAttachment>[
          for (var i = 0; i < state.draft.media.length; i++)
            MediaAttachment(
              id: '${entryId}_$i',
              feedbackId: entryId,
              localPath: state.draft.media[i].path,
              type: state.draft.media[i].type,
              createdAt: now,
            ),
        ],
        fieldValues: <CustomFieldValue>[
          for (final item in state.draft.customValues.entries)
            if (item.value.trim().isNotEmpty)
              CustomFieldValue(
                fieldId: item.key,
                value: item.value.trim(),
              ),
        ],
      );
      await submitFeedback(entry);
      emit(
        state.copyWith(status: FeedbackStatus.saved, step: 3),
      );
    } on Failure catch (e) {
      emit(
        state.copyWith(
          status: FeedbackStatus.failure,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: FeedbackStatus.failure,
          errorMessage: 'Could not save the feedback. Please try again.',
        ),
      );
    }
  }

  void _onFeedbackReset(FeedbackReset event, Emitter<FeedbackState> emit) {
    emit(const FeedbackState());
  }

  Future<void> _onLoadEntriesRequested(
    LoadEntriesRequested event,
    Emitter<FeedbackState> emit,
  ) async {
    emit(
      state.copyWith(
        status: FeedbackStatus.loadingEntries,
        clearError: true,
        clearExportPath: true,
      ),
    );
    try {
      final entries = await getAllFeedback();
      emit(
        state.copyWith(
          status: FeedbackStatus.entriesLoaded,
          entries: entries,
        ),
      );
    } on Failure catch (e) {
      emit(
        state.copyWith(
          status: FeedbackStatus.failure,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: FeedbackStatus.failure,
          errorMessage: 'Could not load the saved feedback.',
        ),
      );
    }
  }

  Future<void> _onExportRequested(
    ExportRequested event,
    Emitter<FeedbackState> emit,
  ) async {
    emit(
      state.copyWith(
        status: FeedbackStatus.exporting,
        clearError: true,
        clearExportPath: true,
        uploadCompleted: 0,
        uploadTotal: 0,
        uploadProgress: 0.0,
      ),
    );
    try {
      final result = await exportFeedbackCsv(
        selectedColumnIds: event.selectedColumnIds,
        onUploadProgress: (completed, total, progress) {
          if (!emit.isDone) {
            emit(
              state.copyWith(
                status: FeedbackStatus.uploadingMedia,
                uploadCompleted: completed,
                uploadTotal: total,
                uploadProgress: progress,
              ),
            );
          }
        },
        onGeneratingCsv: () {
          if (!emit.isDone) {
            emit(state.copyWith(status: FeedbackStatus.exporting));
          }
        },
      );
      emit(
        state.copyWith(
          status: FeedbackStatus.exported,
          exportedFilePath: result.filePath,
          exportResult: result,
        ),
      );
    } on Failure catch (e) {
      emit(
        state.copyWith(
          status: FeedbackStatus.failure,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: FeedbackStatus.failure,
          errorMessage: 'Export failed. Please try again.',
        ),
      );
    }
  }
}
