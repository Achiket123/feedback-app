import 'package:sqflite/sqflite.dart';

import '../../core/constants/app_constants.dart';
import '../../services/database_service.dart';
import '../models/custom_field_value_model.dart';
import '../models/feedback_entry_model.dart';
import '../models/media_attachment_model.dart';
import 'feedback_local_datasource.dart';

class FeedbackLocalDataSourceImpl implements FeedbackLocalDataSource {
  FeedbackLocalDataSourceImpl(this._databaseService);

  final DatabaseService _databaseService;

  Future<Database> get _db => _databaseService.database;

  @override
  Future<void> insertFeedback(FeedbackEntryModel entry) async {
    final db = await _db;
    // One transaction so an entry, its media, and its custom field values are
    // never half-saved.
    await db.transaction((txn) async {
      await txn.insert(
        AppConstants.feedbackTable,
        entry.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      for (final media in entry.media) {
        final model = media is MediaAttachmentModel
            ? media
            : MediaAttachmentModel.fromEntity(media);
        await txn.insert(
          AppConstants.mediaTable,
          model.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await txn.delete(
        AppConstants.feedbackFieldValuesTable,
        where: 'feedback_id = ?',
        whereArgs: <Object?>[entry.id],
      );
      for (final fieldValue in entry.fieldValues) {
        final model = fieldValue is CustomFieldValueModel
            ? fieldValue
            : CustomFieldValueModel.fromEntity(fieldValue);
        await txn.insert(
          AppConstants.feedbackFieldValuesTable,
          model.toMap(entry.id),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  @override
  Future<List<FeedbackEntryModel>> getAllFeedback() async {
    final db = await _db;
    final rows = await db.query(
      AppConstants.feedbackTable,
      orderBy: 'created_at DESC',
    );
    final entries = <FeedbackEntryModel>[];
    for (final row in rows) {
      final feedbackId = row['id'] as String;
      final mediaRows = await db.query(
        AppConstants.mediaTable,
        where: 'feedback_id = ?',
        whereArgs: <Object?>[feedbackId],
      );
      final media = mediaRows
          .map(MediaAttachmentModel.fromMap)
          .toList(growable: false);
      final fieldValueRows = await db.query(
        AppConstants.feedbackFieldValuesTable,
        where: 'feedback_id = ?',
        whereArgs: <Object?>[feedbackId],
      );
      final fieldValues = fieldValueRows
          .map(CustomFieldValueModel.fromMap)
          .toList(growable: false);
      entries.add(
        FeedbackEntryModel.fromMap(
          row,
          media: media,
          fieldValues: fieldValues,
        ),
      );
    }
    return entries;
  }

  @override
  Future<void> deleteFeedback(String id) async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.delete(
        AppConstants.feedbackFieldValuesTable,
        where: 'feedback_id = ?',
        whereArgs: <Object?>[id],
      );
      await txn.delete(
        AppConstants.mediaTable,
        where: 'feedback_id = ?',
        whereArgs: <Object?>[id],
      );
      await txn.delete(
        AppConstants.feedbackTable,
        where: 'id = ?',
        whereArgs: <Object?>[id],
      );
    });
  }

  @override
  Future<void> updateMediaRemoteUrl(String mediaId, String remoteUrl) async {
    final db = await _db;
    await db.update(
      AppConstants.mediaTable,
      <String, Object?>{'remote_url': remoteUrl},
      where: 'id = ?',
      whereArgs: <Object?>[mediaId],
    );
  }
}
