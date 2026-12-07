import 'package:equatable/equatable.dart';

/// Represents one selectable column in the exported CSV.
/// Built-in columns use ids: 'owner', 'userDetails', 'bug', 'deviceMedia'.
/// Custom field columns use the custom field's id.
class ExportColumn extends Equatable {
  const ExportColumn({
    required this.id,
    required this.label,
  });

  final String id;
  final String label;

  static const String ownerId = 'owner';
  static const String userDetailsId = 'userDetails';
  static const String bugId = 'bug';
  static const String deviceMediaId = 'deviceMedia';

  static const List<ExportColumn> builtInColumns = <ExportColumn>[
    ExportColumn(id: ownerId, label: 'Device Owner'),
    ExportColumn(id: userDetailsId, label: 'User Details'),
    ExportColumn(id: bugId, label: 'Bug/Issue'),
    ExportColumn(
      id: deviceMediaId,
      label: 'User Device Description and Media Links',
    ),
  ];

  @override
  List<Object?> get props => <Object?>[id, label];
}
