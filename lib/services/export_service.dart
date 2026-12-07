import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../core/constants/app_constants.dart';
import '../core/errors/failures.dart';

class ExportService {
  static const String _filePrefix = 'feedback_export_';

  static const MethodChannel _channel = MethodChannel(
    'app.export/downloads',
  );

  Future<String> writeCsv(String csvContent) async {
    final fileName = '$_filePrefix${_timestamp()}.csv';

    try {
      if (Platform.isAndroid) {
        final uri = await _channel.invokeMethod<String>(
          'saveCsv',
          {
            'fileName': fileName,
            'content': csvContent,
            'folderName': AppConstants.exportFolderName,
          },
        );

        if (uri == null || uri.isEmpty) {
          throw Exception('Android returned an empty file URI');
        }

        return uri;
      }

      final directory = await _exportDirectory();

      final file = File('${directory.path}/$fileName');

      await file.writeAsString(
        csvContent,
        encoding: utf8,
        flush: true,
      );

      return file.path;
    } on PlatformException catch (e) {
      throw ExportFailure(
        'Could not export CSV: ${e.message ?? e.code}',
      );
    } catch (e) {
      throw ExportFailure('Could not write the CSV file: $e');
    }
  }

  Future<Directory> _exportDirectory() async {
    final downloads = await getDownloadsDirectory();

    if (downloads == null) {
      throw const ExportFailure(
        'Downloads directory is not available on this device.',
      );
    }

    final directory = Directory(
      '${downloads.path}/${AppConstants.exportFolderName}',
    );

    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    return directory;
  }

  String _timestamp() {
    final now = DateTime.now();

    String two(int value) => value.toString().padLeft(2, '0');

    return '${now.year}${two(now.month)}${two(now.day)}_'
        '${two(now.hour)}${two(now.minute)}${two(now.second)}'
        '${now.millisecond.toString().padLeft(3, '0')}';
  }
}
