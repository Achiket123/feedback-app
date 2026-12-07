import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/country_codes.dart';

class DatabaseService {
  Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    final databasesPath = await getDatabasesPath();
    final path = p.join(databasesPath, AppConstants.databaseName);
    _database = await openDatabase(
      path,
      version: AppConstants.databaseVersion,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
    return _database!;
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${AppConstants.feedbackTable} (
        id TEXT PRIMARY KEY,
        owner_id TEXT NOT NULL,
        owner_email TEXT NOT NULL,
        user_name TEXT NOT NULL,
        user_email TEXT NOT NULL,
        user_contact TEXT NOT NULL,
        bug_title TEXT NOT NULL,
        bug_description TEXT NOT NULL,
        device_info TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE ${AppConstants.mediaTable} (
        id TEXT PRIMARY KEY,
        feedback_id TEXT NOT NULL,
        local_path TEXT NOT NULL,
        remote_url TEXT,
        type TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        FOREIGN KEY (feedback_id)
          REFERENCES ${AppConstants.feedbackTable} (id) ON DELETE CASCADE
      )
    ''');
    await _createCustomFieldTables(db);
    await _seedDefaultCustomFieldsIfEmpty(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createCustomFieldTables(db);
      await _seedDefaultCustomFieldsIfEmpty(db);
    }
    if (oldVersion < 3) {
      await _addRemoteUrlColumnIfMissing(db);
    }
  }

  Future<void> _addRemoteUrlColumnIfMissing(Database db) async {
    final columns = await db.rawQuery(
      'PRAGMA table_info(${AppConstants.mediaTable})',
    );
    final hasRemoteUrl = columns.any((col) => col['name'] == 'remote_url');
    if (!hasRemoteUrl) {
      await db.execute(
        'ALTER TABLE ${AppConstants.mediaTable} ADD COLUMN remote_url TEXT',
      );
    }
  }

  Future<void> _createCustomFieldTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${AppConstants.customFieldsTable} (
        id TEXT PRIMARY KEY,
        label TEXT NOT NULL,
        type TEXT NOT NULL,
        required INTEGER NOT NULL,
        options TEXT NOT NULL,
        default_country_code TEXT NOT NULL,
        sort_order INTEGER NOT NULL,
        is_built_in INTEGER NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${AppConstants.feedbackFieldValuesTable} (
        id TEXT PRIMARY KEY,
        feedback_id TEXT NOT NULL,
        field_id TEXT NOT NULL,
        value TEXT NOT NULL,
        FOREIGN KEY (feedback_id)
          REFERENCES ${AppConstants.feedbackTable} (id) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> _seedDefaultCustomFieldsIfEmpty(Database db) async {
    final count = Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM ${AppConstants.customFieldsTable}',
          ),
        ) ??
        0;
    if (count > 0) {
      return;
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.insert(AppConstants.customFieldsTable, <String, Object?>{
      'id': 'seed_age',
      'label': 'Age',
      'type': 'number',
      'required': 0,
      'options': jsonEncode(const <String>[]),
      'default_country_code': CountryCodes.defaultCode,
      'sort_order': 0,
      'is_built_in': 0,
      'created_at': now,
    });
    await db.insert(AppConstants.customFieldsTable, <String, Object?>{
      'id': 'seed_preferred_contact',
      'label': 'Preferred contact method',
      'type': 'dropdown',
      'required': 0,
      'options': jsonEncode(const <String>['Call', 'Email', 'WhatsApp']),
      'default_country_code': CountryCodes.defaultCode,
      'sort_order': 1,
      'is_built_in': 0,
      'created_at': now + 1,
    });
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
