import 'package:equatable/equatable.dart';

/// One media file attached to a feedback entry. [type] is 'image' or 'video',
/// [localPath] is the path of the copy stored in the Downloads folder, and
/// [remoteUrl] is the Firebase Storage download URL once uploaded at export.
class MediaAttachment extends Equatable {
  const MediaAttachment({
    required this.id,
    required this.feedbackId,
    required this.localPath,
    required this.type,
    required this.createdAt,
    this.remoteUrl,
  });

  final String id;
  final String feedbackId;
  final String localPath;
  final String type;
  final DateTime createdAt;
  final String? remoteUrl;

  MediaAttachment copyWith({
    String? id,
    String? feedbackId,
    String? localPath,
    String? type,
    DateTime? createdAt,
    String? remoteUrl,
  }) {
    return MediaAttachment(
      id: id ?? this.id,
      feedbackId: feedbackId ?? this.feedbackId,
      localPath: localPath ?? this.localPath,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      remoteUrl: remoteUrl ?? this.remoteUrl,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        feedbackId,
        localPath,
        type,
        createdAt,
        remoteUrl,
      ];
}
