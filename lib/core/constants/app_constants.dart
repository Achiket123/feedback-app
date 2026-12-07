class AppConstants {
  const AppConstants._();

  static const String appName = 'Feedback';
  static const String databaseName = 'feedback_app.db';
  static const int databaseVersion = 3;

  static const String feedbackTable = 'feedback_entries';
  static const String mediaTable = 'media_attachments';
  static const String customFieldsTable = 'custom_fields';
  static const String feedbackFieldValuesTable = 'feedback_field_values';

  static const String mediaFolderName = 'feedback_app_media';
  static const String exportFolderName = 'feedback_app';
  static const String storageMediaFolder = 'feedback_media';

  static const int thankYouRedirectSeconds = 3;
  static const int maxBugTitleLength = 120;
  static const int maxBugDescriptionLength = 2000;

  static const List<String> csvHeaders = <String>[
    'Device Owner',
    'User Details',
    'Bug/Issue',
    'User Device Description and Media Links',
  ];

  static const List<String> stepLabels = <String>[
    'Sign In',
    'User',
    'Issue',
    'Media',
    'Done',
  ];
}
