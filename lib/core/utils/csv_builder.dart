import 'package:csv/csv.dart';

import '../../domain/entities/export_column.dart';
import '../../domain/entities/feedback_entry.dart';
import '../../domain/entities/media_attachment.dart';

/// Builds the export CSV. Pure Dart (no Flutter dependency) so it can be
/// unit-tested with plain `dart test` / `flutter test`.
class CsvBuilder {
  const CsvBuilder._();

  static String build(
    List<FeedbackEntry> entries, {
    List<ExportColumn> columns = ExportColumn.builtInColumns,
  }) {
    final headers = columns.map((c) => c.label).toList(growable: false);
    final rows = <List<dynamic>>[headers];
    for (final entry in entries) {
      final valueMap = <String, String>{
        for (final fv in entry.fieldValues) fv.fieldId: fv.value,
      };
      final row = <dynamic>[
        for (final column in columns) _cellForColumn(entry, column.id, valueMap),
      ];
      rows.add(row);
    }
    return const ListToCsvConverter().convert(rows);
  }

  static String _cellForColumn(
    FeedbackEntry entry,
    String columnId,
    Map<String, String> customValueMap,
  ) {
    switch (columnId) {
      case ExportColumn.ownerId:
        return entry.ownerEmail;
      case ExportColumn.userDetailsId:
        return _userDetails(entry);
      case ExportColumn.bugId:
        return '${entry.bugTitle} — ${entry.bugDescription}';
      case ExportColumn.deviceMediaId:
        return _deviceAndMedia(entry);
      default:
        return customValueMap[columnId] ?? '';
    }
  }

  static String _userDetails(FeedbackEntry entry) {
    final contact = entry.userContact.trim();
    final base = '${entry.userName} < ${entry.userEmail} >';
    return contact.isEmpty ? base : '$base ($contact)';
  }

  static String _deviceAndMedia(FeedbackEntry entry) {
    final media = entry.media
        .map(_mediaLink)
        .where((link) => link.isNotEmpty)
        .join('; ');
    if (media.isEmpty) {
      return entry.deviceInfo;
    }
    return '${entry.deviceInfo}; $media';
  }

  static String _mediaLink(MediaAttachment attachment) {
    final remoteUrl = attachment.remoteUrl?.trim();
    if (remoteUrl != null && remoteUrl.isNotEmpty) {
      return remoteUrl;
    }
    return attachment.localPath;
  }
}
