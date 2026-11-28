# SQLite Database Schema — KALAMNA (`kalamna_local.db`)

Implemented in `lib/data/local_database/kalamna_database.dart` with `PRAGMA foreign_keys = ON`.

## Tables

### 1. `translations`
Stores local text and voice translation history.
- `id` (`INTEGER PRIMARY KEY AUTOINCREMENT`)
- `source_text` (`TEXT NOT NULL`)
- `translated_text` (`TEXT NOT NULL`)
- `source_lang` (`TEXT NOT NULL CHECK (source_lang IN ('ar-SD', 'ar', 'en'))`)
- `target_lang` (`TEXT NOT NULL CHECK (target_lang IN ('ar-SD', 'ar', 'en') AND target_lang != source_lang)`)
- `input_mode` (`TEXT NOT NULL CHECK (input_mode IN ('text', 'voice'))`)
- `audio_path` (`TEXT NULL`)
- `model_version_id` (`TEXT NULL`)
- `confidence_score` (`REAL NULL CHECK (confidence_score IS NULL OR (confidence_score >= 0.0 AND confidence_score <= 1.0))`)
- `is_favorite` (`INTEGER NOT NULL DEFAULT 0 CHECK (is_favorite IN (0, 1))`)
- `created_at` (`TEXT NOT NULL`)

### 2. `dictionary`
Sudanese dialect terms mapped to MSA and English.
- `id` (`INTEGER PRIMARY KEY AUTOINCREMENT`)
- `external_id` (`TEXT NOT NULL UNIQUE`)
- `sudanese_term`, `msa_equivalent`, `english_equivalent` (`TEXT NOT NULL`)
- `region` (`TEXT NOT NULL DEFAULT 'عام'`)
- `category` (`TEXT NOT NULL DEFAULT 'general'`)
- `example_sudanese` (`TEXT NULL`)
- `is_user_added` (`INTEGER NOT NULL DEFAULT 0 CHECK (is_user_added IN (0, 1))`)
- `created_at` (`TEXT NOT NULL`)

### 3. `corrections`
User-provided corrections linked to `translations(id)` via `ON DELETE CASCADE`.
- `id` (`INTEGER PRIMARY KEY AUTOINCREMENT`)
- `translation_id` (`INTEGER NOT NULL`, `FOREIGN KEY (translation_id) REFERENCES translations (id) ON DELETE CASCADE`)
- `original_translation` (`TEXT NOT NULL`)
- `corrected_translation` (`TEXT NOT NULL`)
- `notes` (`TEXT NULL`)
- `approved_for_training` (`INTEGER NOT NULL DEFAULT 0 CHECK (approved_for_training IN (0, 1))`)
- `created_at` (`TEXT NOT NULL`)

### 4. `user_settings`
Single-row settings (`id INTEGER PRIMARY KEY CHECK (id = 1)`):
- `app_locale` (`TEXT NOT NULL DEFAULT 'ar' CHECK (app_locale IN ('ar', 'en'))`)
- `default_source_lang` (`TEXT NOT NULL DEFAULT 'ar-SD' CHECK (default_source_lang IN ('ar-SD', 'ar', 'en'))`)
- `default_target_lang` (`TEXT NOT NULL DEFAULT 'en' CHECK (default_target_lang IN ('ar-SD', 'ar', 'en') AND default_target_lang != default_source_lang)`)
- `theme_mode` (`TEXT NOT NULL DEFAULT 'system' CHECK (theme_mode IN ('light', 'dark', 'system'))`)
- `allow_dataset_collection` (`INTEGER NOT NULL DEFAULT 0 CHECK (allow_dataset_collection IN (0, 1))`)
- `auto_save_history` (`INTEGER NOT NULL DEFAULT 1 CHECK (auto_save_history IN (0, 1))`)
- `updated_at` (`TEXT NOT NULL`)

### 5. `model_versions`
Tracks installed offline ASR, translation, and NLP models.
- `id` (`INTEGER PRIMARY KEY AUTOINCREMENT`)
- `model_key` (`TEXT NOT NULL`)
- `model_type` (`TEXT NOT NULL CHECK (model_type IN ('asr', 'translation', 'nlp'))`)
- `version` (`TEXT NOT NULL`)
- `file_path` (`TEXT NOT NULL`)
- `expected_sha256` (`TEXT NOT NULL`)
- `file_size_bytes` (`INTEGER NOT NULL CHECK (file_size_bytes >= 0)`)
- `min_ram_mb` (`INTEGER NOT NULL DEFAULT 512 CHECK (min_ram_mb > 0)`)
- `is_active` (`INTEGER NOT NULL DEFAULT 0 CHECK (is_active IN (0, 1))`)
- `is_verified` (`INTEGER NOT NULL DEFAULT 0 CHECK (is_verified IN (0, 1))`)
- `installed_at` (`TEXT NOT NULL`)
- `UNIQUE (model_key, version)`

### 6. `dataset_contributions`
Local-only dataset records; `consent_granted` is constrained to `1` (`CHECK (consent_granted = 1)`).
- `id` (`INTEGER PRIMARY KEY AUTOINCREMENT`)
- `source_lang` (`TEXT NOT NULL CHECK (source_lang IN ('ar-SD', 'ar', 'en'))`)
- `target_lang` (`TEXT NOT NULL CHECK (target_lang IN ('ar-SD', 'ar', 'en') AND target_lang != source_lang)`)
- `audio_file_path` (`TEXT NULL`)
- `transcript_text` (`TEXT NOT NULL`)
- `translated_text` (`TEXT NOT NULL`)
- `consent_granted` (`INTEGER NOT NULL CHECK (consent_granted = 1)`)
- `consent_timestamp` (`TEXT NOT NULL`)
- `exported` (`INTEGER NOT NULL DEFAULT 0 CHECK (exported IN (0, 1))`)
- `created_at` (`TEXT NOT NULL`)

## Indexes
- `idx_translations_created_at` on `translations (created_at DESC)`
- `idx_dictionary_sudanese_term` on `dictionary (sudanese_term)`
- `idx_corrections_translation_id` on `corrections (translation_id)`
- `idx_model_versions_type_active` on `model_versions (model_type, is_active)`
