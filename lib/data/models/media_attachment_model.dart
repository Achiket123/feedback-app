import '../../domain/entities/media_attachment.dart';

class MediaAttachmentModel extends MediaAttachment {
  const MediaAttachmentModel({
    required super.id,
    required super.feedbackId,
    required super.localPath,
    required super.type,
    required super.createdAt,
    super.remoteUrl,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'feedback_id': feedbackId,
      'local_path': localPath,
      'remote_url': remoteUrl,
      'type': type,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  factory MediaAttachmentModel.fromMap(Map<String, dynamic> map) {
    return MediaAttachmentModel(
      id: map['id'] as String,
      feedbackId: map['feedback_id'] as String,
      localPath: map['local_path'] as String,
      remoteUrl: map['remote_url'] as String?,
      type: map['type'] as String,
      createdAt:
          DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    );
  }

  factory MediaAttachmentModel.fromEntity(MediaAttachment entity) {
    return MediaAttachmentModel(
      id: entity.id,
      feedbackId: entity.feedbackId,
      localPath: entity.localPath,
      remoteUrl: entity.remoteUrl,
      type: entity.type,
      createdAt: entity.createdAt,
    );
  }
}
