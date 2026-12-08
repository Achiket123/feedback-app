import '../models/feedback_entry_model.dart';

abstract class FeedbackLocalDataSource {
  Future<void> insertFeedback(FeedbackEntryModel entry);

  Future<List<FeedbackEntryModel>> getAllFeedback();

  Future<void> deleteFeedback(String id);

  Future<void> updateMediaRemoteUrl(String mediaId, String remoteUrl);
}
