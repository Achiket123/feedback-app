import '../entities/feedback_entry.dart';
import '../repositories/feedback_repository.dart';

class GetAllFeedback {
  GetAllFeedback(this._repository);

  final FeedbackRepository _repository;

  Future<List<FeedbackEntry>> call() => _repository.getAllFeedback();
}
