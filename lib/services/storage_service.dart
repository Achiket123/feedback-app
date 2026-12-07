import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../core/constants/app_constants.dart';
import '../core/errors/failures.dart';

class StorageService {
  Future<Directory> _downloadsDirectory() async {
    final downloads = await getDownloadsDirectory();
    if (downloads != null) {
      return downloads;
    }

    return getApplicationDocumentsDirectory();
  }

  Future<String> saveMedia(XFile file, {required String type}) async {
    try {
      final downloads = await _downloadsDirectory();
      final mediaDir = Directory(
        '${downloads.path}/${AppConstants.mediaFolderName}',
      );
      if (!await mediaDir.exists()) {
        await mediaDir.create(recursive: true);
      }
      final extension = file.path.split('.').last.toLowerCase();
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}_$type.$extension';
      final saved = await File(file.path).copy('${mediaDir.path}/$fileName');
      return saved.path;
    } catch (e) {
      throw StorageFailure('Could not save the $type file: $e');
    }
  }
}
