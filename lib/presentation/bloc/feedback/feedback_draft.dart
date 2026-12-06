import 'package:equatable/equatable.dart';

/// One media file attached to the in-progress feedback draft.
class MediaDraft extends Equatable {
  const MediaDraft({required this.path, required this.type});

  /// Absolute path of the copy stored in the Downloads folder.
  final String path;

  /// 'image' or 'video'.
  final String type;

  @override
  List<Object?> get props => <Object?>[path, type];
}

/// The feedback being collected across the three form steps. The draft lives
/// in the FeedbackBloc state so every screen reads and updates the same
/// object and a rotation never loses entered data.
class FeedbackDraft extends Equatable {
  const FeedbackDraft({
    this.userName = '',
    this.userEmail = '',
    this.userContact = '',
    this.bugTitle = '',
    this.bugDescription = '',
    this.media = const <MediaDraft>[],
    this.customValues = const <String, String>{},
  });

  final String userName;
  final String userEmail;
  final String userContact;
  final String bugTitle;
  final String bugDescription;
  final List<MediaDraft> media;
  final Map<String, String> customValues;

  FeedbackDraft copyWith({
    String? userName,
    String? userEmail,
    String? userContact,
    String? bugTitle,
    String? bugDescription,
    List<MediaDraft>? media,
    Map<String, String>? customValues,
  }) {
    return FeedbackDraft(
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      userContact: userContact ?? this.userContact,
      bugTitle: bugTitle ?? this.bugTitle,
      bugDescription: bugDescription ?? this.bugDescription,
      media: media ?? this.media,
      customValues: customValues ?? this.customValues,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        userName,
        userEmail,
        userContact,
        bugTitle,
        bugDescription,
        media,
        customValues,
      ];
}
