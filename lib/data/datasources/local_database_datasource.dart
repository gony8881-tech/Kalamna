import 'package:sqflite/sqflite.dart';

import '../../core/errors/app_failures.dart';
import '../local_database/kalamna_database.dart';

/// مصدر البيانات المحلي المسؤول عن تنفيذ استعلامات SQLite بأمان
class LocalDatabaseDataSource {
  final KalamnaDatabase _dbHelper;

  const LocalDatabaseDataSource(this._dbHelper);

  Future<Database> get db async {
    try {
      return await _dbHelper.database;
    } catch (e) {
      throw DatabaseFailure('Failed to open local SQLite database: $e');
    }
  }
}
