import '../entities/feedback_entry.dart';

abstract class FeedbackRepository {
  Future<void> saveFeedback(FeedbackEntry entry);

  Future<List<FeedbackEntry>> getAllFeedback();

  Future<void> deleteFeedback(String id);

  Future<void> updateMediaRemoteUrl(String mediaId, String remoteUrl);
}
