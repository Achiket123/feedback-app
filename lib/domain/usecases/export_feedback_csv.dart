import '../../core/errors/failures.dart';
import '../../core/utils/csv_builder.dart';
import '../../services/export_service.dart';
import '../../services/media_upload_service.dart';
import '../entities/export_column.dart';
import '../entities/export_result.dart';
import '../entities/feedback_entry.dart';
import '../entities/media_attachment.dart';
import '../repositories/custom_field_repository.dart';
import '../repositories/feedback_repository.dart';

typedef MediaUploadProgressCallback = void Function(
  int completed,
  int total,
  double progress,
);

class ExportFeedbackCsv {
  ExportFeedbackCsv(
    this._repository,
    this._customFieldRepository,
    this._exportService,
    this._mediaUploadService,
  );

  final FeedbackRepository _repository;
  final CustomFieldRepository _customFieldRepository;
  final ExportService _exportService;
  final MediaUploadService _mediaUploadService;

  Future<ExportResult> call({
    List<String>? selectedColumnIds,
    MediaUploadProgressCallback? onUploadProgress,
    void Function()? onGeneratingCsv,
  }) async {
    final entries = await _repository.getAllFeedback();
    final customFields = await _customFieldRepository.getCustomFields();

    final availableColumns = <ExportColumn>[
      ...ExportColumn.builtInColumns,
      for (final field in customFields)
        ExportColumn(id: field.id, label: field.label),
    ];

    final columnsToExport = selectedColumnIds == null
        ? availableColumns
        : _resolveSelectedColumns(availableColumns, selectedColumnIds);

    final includesMediaColumn = columnsToExport.any(
      (column) => column.id == ExportColumn.deviceMediaId,
    );

    var uploadedMediaCount = 0;
    var skippedMediaCount = 0;
    var failedMediaCount = 0;
    final failureReasons = <String>[];

    final updatedEntries = await _uploadPendingMediaIfNeeded(
      entries: entries,
      includesMediaColumn: includesMediaColumn,
      onUploadProgress: onUploadProgress,
      onResult: (uploaded, skipped, failed, reasons) {
        uploadedMediaCount = uploaded;
        skippedMediaCount = skipped;
        failedMediaCount = failed;
        failureReasons.addAll(reasons);
      },
    );

    onGeneratingCsv?.call();
    final csv = CsvBuilder.build(updatedEntries, columns: columnsToExport);
    final filePath = await _exportService.writeCsv(csv);

    return ExportResult(
      filePath: filePath,
      uploadedMediaCount: uploadedMediaCount,
      skippedMediaCount: skippedMediaCount,
      failedMediaCount: failedMediaCount,
      uploadErrorMessages: failureReasons.toSet().toList(growable: false),
    );
  }

  Future<List<FeedbackEntry>> _uploadPendingMediaIfNeeded({
    required List<FeedbackEntry> entries,
    required bool includesMediaColumn,
    required MediaUploadProgressCallback? onUploadProgress,
    required void Function(
      int uploaded,
      int skipped,
      int failed,
      List<String> reasons,
    ) onResult,
  }) async {
    if (!includesMediaColumn) {
      onResult(0, 0, 0, const <String>[]);
      return entries;
    }

    var totalToUpload = 0;
    var skipped = 0;
    for (final entry in entries) {
      for (final media in entry.media) {
        if (_hasRemoteUrl(media)) {
          skipped++;
        } else {
          totalToUpload++;
        }
      }
    }

    if (totalToUpload == 0) {
      onResult(0, skipped, 0, const <String>[]);
      return entries;
    }

    var completed = 0;
    var uploaded = 0;
    var failed = 0;
    final reasons = <String>[];

    onUploadProgress?.call(0, totalToUpload, 0.0);

    final updatedEntries = <FeedbackEntry>[];
    for (final entry in entries) {
      if (entry.media.isEmpty) {
        updatedEntries.add(entry);
        continue;
      }

      final updatedMedia = <MediaAttachment>[];
      for (final media in entry.media) {
        if (_hasRemoteUrl(media)) {
          updatedMedia.add(media);
          continue;
        }

        try {
          final remoteUrl = await _mediaUploadService.uploadMedia(
            feedbackEntryId: entry.id,
            localPath: media.localPath,
            onProgress: (fileProgress) {
              final overall = (completed + fileProgress) / totalToUpload;
              onUploadProgress?.call(
                completed,
                totalToUpload,
                overall.clamp(0.0, 1.0),
              );
            },
          );
          try {
            await _repository.updateMediaRemoteUrl(media.id, remoteUrl);
          } catch (_) {
            // Best-effort DB update; still use the download URL in this CSV.
          }
          updatedMedia.add(media.copyWith(remoteUrl: remoteUrl));
          uploaded++;
        } on Failure catch (e) {
          failed++;
          reasons.add(e.message);
          updatedMedia.add(media);
        } catch (e) {
          failed++;
          reasons.add('$e');
          updatedMedia.add(media);
        } finally {
          completed++;
          onUploadProgress?.call(
            completed,
            totalToUpload,
            completed / totalToUpload,
          );
        }
      }
      updatedEntries.add(entry.copyWith(media: updatedMedia));
    }

    onResult(uploaded, skipped, failed, reasons);
    return updatedEntries;
  }

  bool _hasRemoteUrl(MediaAttachment media) {
    final url = media.remoteUrl?.trim();
    return url != null && url.isNotEmpty;
  }

  List<ExportColumn> _resolveSelectedColumns(
    List<ExportColumn> availableColumns,
    List<String> selectedIds,
  ) {
    final byId = <String, ExportColumn>{
      for (final column in availableColumns) column.id: column,
    };
    return <ExportColumn>[
      for (final id in selectedIds)
        if (byId.containsKey(id)) byId[id]!,
    ];
  }
}
