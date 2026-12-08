import '../../core/errors/failures.dart';
import '../../domain/entities/feedback_entry.dart';
import '../../domain/repositories/feedback_repository.dart';
import '../datasources/feedback_local_datasource.dart';
import '../models/feedback_entry_model.dart';

class FeedbackRepositoryImpl implements FeedbackRepository {
  FeedbackRepositoryImpl(this._dataSource);

  final FeedbackLocalDataSource _dataSource;

  @override
  Future<void> saveFeedback(FeedbackEntry entry) async {
    try {
      await _dataSource.insertFeedback(FeedbackEntryModel.fromEntity(entry));
    } catch (e) {
      throw DatabaseFailure('Could not save feedback: $e');
    }
  }

  @override
  Future<List<FeedbackEntry>> getAllFeedback() async {
    try {
      return await _dataSource.getAllFeedback();
    } catch (e) {
      throw DatabaseFailure('Could not load feedback: $e');
    }
  }

  @override
  Future<void> deleteFeedback(String id) async {
    try {
      await _dataSource.deleteFeedback(id);
    } catch (e) {
      throw DatabaseFailure('Could not delete feedback: $e');
    }
  }

  @override
  Future<void> updateMediaRemoteUrl(String mediaId, String remoteUrl) async {
    try {
      await _dataSource.updateMediaRemoteUrl(mediaId, remoteUrl);
    } catch (e) {
      throw DatabaseFailure('Could not save media URL: $e');
    }
  }
}
