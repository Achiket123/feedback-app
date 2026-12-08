import 'package:sqflite/sqflite.dart';

import '../../core/constants/app_constants.dart';
import '../../services/database_service.dart';
import '../models/custom_field_model.dart';
import 'custom_field_local_datasource.dart';

class CustomFieldLocalDataSourceImpl implements CustomFieldLocalDataSource {
  CustomFieldLocalDataSourceImpl(this._databaseService);

  final DatabaseService _databaseService;

  Future<Database> get _db => _databaseService.database;

  @override
  Future<List<CustomFieldModel>> getCustomFields() async {
    final db = await _db;
    final rows = await db.query(
      AppConstants.customFieldsTable,
      orderBy: 'sort_order ASC, created_at ASC',
    );
    return rows.map(CustomFieldModel.fromMap).toList(growable: false);
  }

  @override
  Future<void> saveCustomField(CustomFieldModel field) async {
    final db = await _db;
    await db.insert(
      AppConstants.customFieldsTable,
      field.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteCustomField(String id) async {
    final db = await _db;
    await db.delete(
      AppConstants.customFieldsTable,
      where: 'id = ? AND is_built_in = 0',
      whereArgs: <Object?>[id],
    );
  }

  @override
  Future<void> updateFieldOrder(List<CustomFieldModel> fields) async {
    final db = await _db;
    await db.transaction((txn) async {
      for (var i = 0; i < fields.length; i++) {
        await txn.update(
          AppConstants.customFieldsTable,
          <String, Object?>{'sort_order': i},
          where: 'id = ?',
          whereArgs: <Object?>[fields[i].id],
        );
      }
    });
  }
}
