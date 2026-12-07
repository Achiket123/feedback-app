import 'dart:async';
import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart' as p;

import '../core/constants/app_constants.dart';
import '../core/errors/failures.dart';

class MediaUploadService {
  MediaUploadService({FirebaseStorage? storage}) : _storageOverride = storage;

  final FirebaseStorage? _storageOverride;

  FirebaseStorage get _storage =>
      _storageOverride ?? FirebaseStorage.instance;

  Future<String> uploadMedia({
    required String feedbackEntryId,
    required String localPath,
    void Function(double progress)? onProgress,
  }) async {
    final file = File(localPath);
    if (!await file.exists()) {
      throw StorageFailure(
        'Local media file not found: ${p.basename(localPath)}',
      );
    }

    final fileName = p.basename(localPath);
    final storagePath =
        '${AppConstants.storageMediaFolder}/$feedbackEntryId/$fileName';

    StreamSubscription<TaskSnapshot>? progressSub;
    try {
      final ref = _storage.ref().child(storagePath);
      final task = ref.putFile(file);

      if (onProgress != null) {
        progressSub = task.snapshotEvents.listen(
          (snapshot) {
            final total = snapshot.totalBytes;
            if (total > 0) {
              onProgress(snapshot.bytesTransferred / total);
            }
          },
          onError: (_) {},
          cancelOnError: true,
        );
      }

      await task;
      final downloadUrl = await ref.getDownloadURL();
      if (downloadUrl.isEmpty) {
        throw const StorageFailure('Firebase Storage returned an empty URL.');
      }
      return downloadUrl;
    } on FirebaseException catch (e) {
      throw StorageFailure(_describeFirebaseError(e));
    } on StorageFailure {
      rethrow;
    } catch (e) {
      throw StorageFailure('Media upload failed: $e');
    } finally {
      await progressSub?.cancel();
    }
  }

  String _describeFirebaseError(FirebaseException e) {
    switch (e.code) {
      case 'no-app':
        return 'Firebase is not configured on this platform.';
      case 'unauthorized':
      case 'permission-denied':
        return 'Permission denied by Firebase Storage rules.';
      case 'unauthenticated':
        return 'Please sign in again to upload media.';
      case 'object-not-found':
      case 'bucket-not-found':
      case 'project-not-found':
        return 'Firebase Storage is not enabled or configured for this project.';
      case 'retry-limit-exceeded':
      case 'network-request-failed':
      case 'unavailable':
        return 'Network unavailable while uploading media.';
      case 'canceled':
        return 'Media upload was cancelled.';
      default:
        return e.message ?? 'Firebase Storage error (${e.code}).';
    }
  }
}
