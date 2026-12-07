import 'package:equatable/equatable.dart';

import 'custom_field.dart';
import 'media_attachment.dart';

/// A single collected feedback entry: who gave it, what the bug is, which
/// device it came from, attached media, and answers to custom fields.
class FeedbackEntry extends Equatable {
  const FeedbackEntry({
    required this.id,
    required this.ownerId,
    required this.ownerEmail,
    required this.userName,
    required this.userEmail,
    required this.userContact,
    required this.bugTitle,
    required this.bugDescription,
    required this.deviceInfo,
    required this.createdAt,
    this.media = const <MediaAttachment>[],
    this.fieldValues = const <CustomFieldValue>[],
  });

  final String id;
  final String ownerId;
  final String ownerEmail;
  final String userName;
  final String userEmail;
  final String userContact;
  final String bugTitle;
  final String bugDescription;
  final String deviceInfo;
  final DateTime createdAt;
  final List<MediaAttachment> media;
  final List<CustomFieldValue> fieldValues;

  FeedbackEntry copyWith({
    String? id,
    String? ownerId,
    String? ownerEmail,
    String? userName,
    String? userEmail,
    String? userContact,
    String? bugTitle,
    String? bugDescription,
    String? deviceInfo,
    DateTime? createdAt,
    List<MediaAttachment>? media,
    List<CustomFieldValue>? fieldValues,
  }) {
    return FeedbackEntry(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      ownerEmail: ownerEmail ?? this.ownerEmail,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      userContact: userContact ?? this.userContact,
      bugTitle: bugTitle ?? this.bugTitle,
      bugDescription: bugDescription ?? this.bugDescription,
      deviceInfo: deviceInfo ?? this.deviceInfo,
      createdAt: createdAt ?? this.createdAt,
      media: media ?? this.media,
      fieldValues: fieldValues ?? this.fieldValues,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        ownerId,
        ownerEmail,
        userName,
        userEmail,
        userContact,
        bugTitle,
        bugDescription,
        deviceInfo,
        createdAt,
        media,
        fieldValues,
      ];
}
