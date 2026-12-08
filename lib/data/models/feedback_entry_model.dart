import '../../domain/entities/feedback_entry.dart';
import 'custom_field_value_model.dart';
import 'media_attachment_model.dart';

class FeedbackEntryModel extends FeedbackEntry {
  const FeedbackEntryModel({
    required super.id,
    required super.ownerId,
    required super.ownerEmail,
    required super.userName,
    required super.userEmail,
    required super.userContact,
    required super.bugTitle,
    required super.bugDescription,
    required super.deviceInfo,
    required super.createdAt,
    super.media = const <MediaAttachmentModel>[],
    super.fieldValues = const <CustomFieldValueModel>[],
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'owner_id': ownerId,
      'owner_email': ownerEmail,
      'user_name': userName,
      'user_email': userEmail,
      'user_contact': userContact,
      'bug_title': bugTitle,
      'bug_description': bugDescription,
      'device_info': deviceInfo,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  factory FeedbackEntryModel.fromMap(
    Map<String, dynamic> map, {
    List<MediaAttachmentModel> media = const <MediaAttachmentModel>[],
    List<CustomFieldValueModel> fieldValues = const <CustomFieldValueModel>[],
  }) {
    return FeedbackEntryModel(
      id: map['id'] as String,
      ownerId: map['owner_id'] as String,
      ownerEmail: map['owner_email'] as String,
      userName: map['user_name'] as String,
      userEmail: map['user_email'] as String,
      userContact: map['user_contact'] as String,
      bugTitle: map['bug_title'] as String,
      bugDescription: map['bug_description'] as String,
      deviceInfo: map['device_info'] as String,
      createdAt:
          DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      media: media,
      fieldValues: fieldValues,
    );
  }

  factory FeedbackEntryModel.fromEntity(FeedbackEntry entity) {
    return FeedbackEntryModel(
      id: entity.id,
      ownerId: entity.ownerId,
      ownerEmail: entity.ownerEmail,
      userName: entity.userName,
      userEmail: entity.userEmail,
      userContact: entity.userContact,
      bugTitle: entity.bugTitle,
      bugDescription: entity.bugDescription,
      deviceInfo: entity.deviceInfo,
      createdAt: entity.createdAt,
      media: entity.media
          .map(MediaAttachmentModel.fromEntity)
          .toList(growable: false),
      fieldValues: entity.fieldValues
          .map(CustomFieldValueModel.fromEntity)
          .toList(growable: false),
    );
  }
}
