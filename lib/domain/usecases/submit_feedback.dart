import '../entities/feedback_entry.dart';
import '../repositories/feedback_repository.dart';

class SubmitFeedback {
  SubmitFeedback(this._repository);

  final FeedbackRepository _repository;

  Future<void> call(FeedbackEntry entry) => _repository.saveFeedback(entry);
}
