import 'package:equatable/equatable.dart';

/// Outcome of exporting feedback entries to CSV, including how many attached
/// media files were uploaded to Firebase Storage, reused from prior uploads,
/// or fell back to local device paths due to upload errors.
class ExportResult extends Equatable {
  const ExportResult({
    required this.filePath,
    this.uploadedMediaCount = 0,
    this.skippedMediaCount = 0,
    this.failedMediaCount = 0,
    this.uploadErrorMessages = const <String>[],
  });

  final String filePath;
  final int uploadedMediaCount;
  final int skippedMediaCount;
  final int failedMediaCount;
  final List<String> uploadErrorMessages;

  bool get hasUploadFailures => failedMediaCount > 0;

  @override
  List<Object?> get props => <Object?>[
        filePath,
        uploadedMediaCount,
        skippedMediaCount,
        failedMediaCount,
        uploadErrorMessages,
      ];
}
