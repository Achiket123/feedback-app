import 'package:feedback_app/core/utils/csv_builder.dart';
import 'package:feedback_app/domain/entities/custom_field.dart';
import 'package:feedback_app/domain/entities/export_column.dart';
import 'package:feedback_app/domain/entities/feedback_entry.dart';
import 'package:feedback_app/domain/entities/media_attachment.dart';
import 'package:test/test.dart';

void main() {
  group('CsvBuilder', () {
    final entry = FeedbackEntry(
      id: '1',
      ownerId: 'owner-1',
      ownerEmail: 'owner@example.com',
      userName: 'Priya Sharma',
      userEmail: 'priya@example.com',
      userContact: '+91 98765 43210',
      bugTitle: 'Crash on checkout',
      bugDescription: 'The app closes when I tap Pay.',
      deviceInfo: 'Android 14, Pixel 7',
      createdAt: DateTime(2026, 12, 5, 21, 30),
      media: <MediaAttachment>[
        MediaAttachment(
          id: '1_0',
          feedbackId: '1',
          localPath: '/storage/Downloads/feedback_app_media/shot.png',
          type: 'image',
          createdAt: DateTime(2026, 12, 5, 21, 30),
        ),
      ],
      fieldValues: const <CustomFieldValue>[
        CustomFieldValue(fieldId: 'seed_age', value: '29'),
        CustomFieldValue(fieldId: 'seed_preferred_contact', value: 'WhatsApp'),
      ],
    );

    test('includes the header row and one row per entry', () {
      final csv = CsvBuilder.build(<FeedbackEntry>[entry]);
      final lines = csv.split(RegExp(r'\r?\n'));
      expect(
        lines.first,
        'Device Owner,User Details,Bug/Issue,'
        'User Device Description and Media Links',
      );
      expect(lines[1], contains('owner@example.com'));
      expect(
        lines[1],
        contains('Priya Sharma < priya@example.com > (+91 98765 43210)'),
      );
      expect(lines[1], contains('Crash on checkout'));
      expect(lines[1], contains('Android 14, Pixel 7'));
      expect(
        lines[1],
        contains('/storage/Downloads/feedback_app_media/shot.png'),
      );
    });

    test('omits the empty contact parentheses when no contact is given', () {
      final withoutContact = FeedbackEntry(
        id: '2',
        ownerId: 'owner-1',
        ownerEmail: 'owner@example.com',
        userName: 'Rahul Verma',
        userEmail: 'rahul@example.com',
        userContact: '',
        bugTitle: 'Slow loading',
        bugDescription: 'The home screen takes 10 seconds to load.',
        deviceInfo: 'Android 13, Samsung A54',
        createdAt: DateTime(2026, 12, 5, 21, 31),
      );
      final csv = CsvBuilder.build(<FeedbackEntry>[withoutContact]);
      expect(csv, contains('Rahul Verma < rahul@example.com >'));
      expect(csv, isNot(contains('()')));
    });

    test('empty list produces only the header row', () {
      final csv = CsvBuilder.build(const <FeedbackEntry>[]);
      expect(
        csv,
        'Device Owner,User Details,Bug/Issue,'
        'User Device Description and Media Links',
      );
    });

    test('builds CSV with only selected built-in and custom columns in order', () {
      const selected = <ExportColumn>[
        ExportColumn(id: ExportColumn.bugId, label: 'Bug/Issue'),
        ExportColumn(id: 'seed_age', label: 'Age'),
        ExportColumn(id: 'missing_field', label: 'Company'),
      ];
      final csv = CsvBuilder.build(<FeedbackEntry>[entry], columns: selected);
      final lines = csv.split(RegExp(r'\r?\n'));
      expect(lines.first, 'Bug/Issue,Age,Company');
      expect(lines[1], 'Crash on checkout — The app closes when I tap Pay.,29,');
      expect(lines[1], isNot(contains('owner@example.com')));
      expect(lines[1], isNot(contains('Priya Sharma')));
    });

    test('uses remoteUrl when stored and falls back to localPath when missing', () {
      final uploaded = FeedbackEntry(
        id: '3',
        ownerId: 'owner-1',
        ownerEmail: 'owner@example.com',
        userName: 'Ananya Rao',
        userEmail: 'ananya@example.com',
        userContact: '',
        bugTitle: 'Layout glitch',
        bugDescription: 'Header overlaps status bar on small screens.',
        deviceInfo: 'Android 14, Pixel 8',
        createdAt: DateTime(2026, 12, 6, 10, 0),
        media: <MediaAttachment>[
          MediaAttachment(
            id: '3_0',
            feedbackId: '3',
            localPath: '/storage/Downloads/feedback_app_media/first.png',
            remoteUrl:
                'https://firebasestorage.googleapis.com/v0/b/feedback-assignment/o/first.png',
            type: 'image',
            createdAt: DateTime(2026, 12, 6, 10, 0),
          ),
          MediaAttachment(
            id: '3_1',
            feedbackId: '3',
            localPath: '/storage/Downloads/feedback_app_media/second.png',
            type: 'image',
            createdAt: DateTime(2026, 12, 6, 10, 0),
          ),
        ],
      );
      final csv = CsvBuilder.build(<FeedbackEntry>[uploaded]);
      final lines = csv.split(RegExp(r'\r?\n'));
      expect(
        lines[1],
        contains(
          'https://firebasestorage.googleapis.com/v0/b/feedback-assignment/o/first.png',
        ),
      );
      expect(
        lines[1],
        isNot(contains('/storage/Downloads/feedback_app_media/first.png')),
      );
      expect(
        lines[1],
        contains('/storage/Downloads/feedback_app_media/second.png'),
      );
    });
  });
}
