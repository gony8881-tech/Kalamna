import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../core/constants/app_constants.dart';

/// مدير قاعدة البيانات المحلية SQLite لتطبيق كلامنا (6 جداول أساسية)
class KalamnaDatabase {
  Database? _database;
  Future<Database>? _openingFuture;

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    _openingFuture ??= _openDatabase();
    try {
      _database = await _openingFuture!;
      return _database!;
    } finally {
      _openingFuture = null;
    }
  }

  Future<Database> _openDatabase() async {
    final dbDir = await getDatabasesPath();
    final dbPath = p.join(dbDir, AppConstants.databaseName);

    return openDatabase(
      dbPath,
      version: AppConstants.databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await createSchema(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await upgradeSchema(db, oldVersion, newVersion);
      },
    );
  }

  /// خطاف الترقية المهيأ لتحديثات المخطط في المراحل القادمة
  static Future<void> upgradeSchema(
    DatabaseExecutor db,
    int oldVersion,
    int newVersion,
  ) async {
    // الإصدار الأول هو خط الأساس في Phase 0؛ تُضاف الترقيات عند رفع databaseVersion
  }

  /// إنشاء مخطط الجداول الستة مع القيود والفهارس والعلاقات
  static Future<void> createSchema(DatabaseExecutor db) async {
    // 1. جدول الترجمات
    await db.execute('''
      CREATE TABLE translations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        source_text TEXT NOT NULL,
        translated_text TEXT NOT NULL,
        source_lang TEXT NOT NULL CHECK (source_lang IN ('ar-SD', 'ar', 'en')),
        target_lang TEXT NOT NULL CHECK (target_lang IN ('ar-SD', 'ar', 'en') AND target_lang != source_lang),
        input_mode TEXT NOT NULL CHECK (input_mode IN ('text', 'voice')),
        audio_path TEXT,
        model_version_id TEXT,
        confidence_score REAL CHECK (confidence_score IS NULL OR (confidence_score >= 0.0 AND confidence_score <= 1.0)),
        is_favorite INTEGER NOT NULL DEFAULT 0 CHECK (is_favorite IN (0, 1)),
        created_at TEXT NOT NULL
      )
    ''');

    // 2. جدول قاموس التعبيرات السودانية
    await db.execute('''
      CREATE TABLE dictionary (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        external_id TEXT NOT NULL UNIQUE,
        sudanese_term TEXT NOT NULL,
        msa_equivalent TEXT NOT NULL,
        english_equivalent TEXT NOT NULL,
        region TEXT NOT NULL DEFAULT 'عام',
        category TEXT NOT NULL DEFAULT 'general',
        example_sudanese TEXT,
        is_user_added INTEGER NOT NULL DEFAULT 0 CHECK (is_user_added IN (0, 1)),
        created_at TEXT NOT NULL
      )
    ''');

    // 3. جدول تصحيحات الترجمة المرتبط بسجل الترجمات
    await db.execute('''
      CREATE TABLE corrections (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        translation_id INTEGER NOT NULL,
        original_translation TEXT NOT NULL,
        corrected_translation TEXT NOT NULL,
        notes TEXT,
        approved_for_training INTEGER NOT NULL DEFAULT 0 CHECK (approved_for_training IN (0, 1)),
        created_at TEXT NOT NULL,
        FOREIGN KEY (translation_id) REFERENCES translations (id) ON DELETE CASCADE
      )
    ''');

    // 4. جدول إعدادات المستخدم (صف وحيد id = 1 مع منع تطابق لغتي المصدر والهدف)
    await db.execute('''
      CREATE TABLE user_settings (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        app_locale TEXT NOT NULL DEFAULT 'ar' CHECK (app_locale IN ('ar', 'en')),
        default_source_lang TEXT NOT NULL DEFAULT 'ar-SD' CHECK (default_source_lang IN ('ar-SD', 'ar', 'en')),
        default_target_lang TEXT NOT NULL DEFAULT 'en' CHECK (default_target_lang IN ('ar-SD', 'ar', 'en') AND default_target_lang != default_source_lang),
        theme_mode TEXT NOT NULL DEFAULT 'system' CHECK (theme_mode IN ('light', 'dark', 'system')),
        allow_dataset_collection INTEGER NOT NULL DEFAULT 0 CHECK (allow_dataset_collection IN (0, 1)),
        auto_save_history INTEGER NOT NULL DEFAULT 1 CHECK (auto_save_history IN (0, 1)),
        updated_at TEXT NOT NULL
      )
    ''');

    // 5. جدول إصدارات النماذج المحلية
    await db.execute('''
      CREATE TABLE model_versions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        model_key TEXT NOT NULL,
        model_type TEXT NOT NULL CHECK (model_type IN ('asr', 'translation', 'nlp')),
        version TEXT NOT NULL,
        file_path TEXT NOT NULL,
        expected_sha256 TEXT NOT NULL,
        file_size_bytes INTEGER NOT NULL CHECK (file_size_bytes >= 0),
        min_ram_mb INTEGER NOT NULL DEFAULT 512 CHECK (min_ram_mb > 0),
        is_active INTEGER NOT NULL DEFAULT 0 CHECK (is_active IN (0, 1)),
        is_verified INTEGER NOT NULL DEFAULT 0 CHECK (is_verified IN (0, 1)),
        installed_at TEXT NOT NULL,
        UNIQUE (model_key, version)
      )
    ''');

    // 6. جدول مساهمات جمع البيانات (محلي افتراضياً ويتطلب موافقة صريحة)
    await db.execute('''
      CREATE TABLE dataset_contributions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        source_lang TEXT NOT NULL CHECK (source_lang IN ('ar-SD', 'ar', 'en')),
        target_lang TEXT NOT NULL CHECK (target_lang IN ('ar-SD', 'ar', 'en') AND target_lang != source_lang),
        audio_file_path TEXT,
        transcript_text TEXT NOT NULL,
        translated_text TEXT NOT NULL,
        consent_granted INTEGER NOT NULL CHECK (consent_granted = 1),
        consent_timestamp TEXT NOT NULL,
        exported INTEGER NOT NULL DEFAULT 0 CHECK (exported IN (0, 1)),
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_translations_created_at ON translations (created_at DESC)',
    );
    await db.execute(
      'CREATE INDEX idx_dictionary_sudanese_term ON dictionary (sudanese_term)',
    );
    await db.execute(
      'CREATE INDEX idx_corrections_translation_id ON corrections (translation_id)',
    );
    await db.execute(
      'CREATE INDEX idx_model_versions_type_active ON model_versions (model_type, is_active)',
    );
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
