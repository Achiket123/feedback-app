import 'package:equatable/equatable.dart';

abstract class FeedbackEvent extends Equatable {
  const FeedbackEvent();

  @override
  List<Object?> get props => <Object?>[];
}

class CustomFieldValueChanged extends FeedbackEvent {
  const CustomFieldValueChanged({
    required this.fieldId,
    required this.value,
  });

  final String fieldId;
  final String value;

  @override
  List<Object?> get props => <Object?>[fieldId, value];
}

class UserDetailsSubmitted extends FeedbackEvent {
  const UserDetailsSubmitted({
    required this.name,
    required this.email,
    required this.contact,
    this.customValues = const <String, String>{},
  });

  final String name;
  final String email;
  final String contact;
  final Map<String, String> customValues;

  @override
  List<Object?> get props => <Object?>[name, email, contact, customValues];
}

class BugDescriptionSubmitted extends FeedbackEvent {
  const BugDescriptionSubmitted({
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  List<Object?> get props => <Object?>[title, description];
}

class MediaAdded extends FeedbackEvent {
  const MediaAdded({required this.path, required this.type});

  final String path;
  final String type;

  @override
  List<Object?> get props => <Object?>[path, type];
}

class MediaRemoved extends FeedbackEvent {
  const MediaRemoved(this.path);

  final String path;

  @override
  List<Object?> get props => <Object?>[path];
}

class PreviousStepRequested extends FeedbackEvent {
  const PreviousStepRequested();
}

class FeedbackSubmitted extends FeedbackEvent {
  const FeedbackSubmitted();
}

/// Clears the draft and returns to step 0 (used after the Thank You screen
/// and when starting over).
class FeedbackReset extends FeedbackEvent {
  const FeedbackReset();
}

class LoadEntriesRequested extends FeedbackEvent {
  const LoadEntriesRequested();
}

/// Fired only after the Export screen has passed biometric authentication.
class ExportRequested extends FeedbackEvent {
  const ExportRequested({
    this.selectedColumnIds,
  });

  final List<String>? selectedColumnIds;

  @override
  List<Object?> get props => <Object?>[selectedColumnIds];
}
