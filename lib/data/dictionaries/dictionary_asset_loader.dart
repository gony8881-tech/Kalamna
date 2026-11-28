import 'dart:convert';
import 'package:flutter/services.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_failures.dart';
import '../../domain/entities/dictionary_entry.dart';

/// قارئ ملف القاموس السوداني من أصول التطبيق المحلية مع التحقق من الحقول الأساسية
class DictionaryAssetLoader {
  Future<List<DictionaryEntry>> loadSeedEntries() async {
    final rawJson = await rootBundle.loadString(AppConstants.dictionaryAssetPath);
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const DatabaseFailure('Malformed dictionary seed root JSON.');
    }

    final items = decoded['entries'];
    if (items is! List) {
      throw const DatabaseFailure('Malformed dictionary entries list.');
    }

    final now = DateTime.now();
    final results = <DictionaryEntry>[];

    for (final rawItem in items) {
      if (rawItem is! Map<String, dynamic>) continue;
      final id = rawItem['id']?.toString().trim() ?? '';
      final sudanese = rawItem['sudanese']?.toString().trim() ?? '';
      final msa = rawItem['msa']?.toString().trim() ?? '';
      final english = rawItem['english']?.toString().trim() ?? '';
      if (id.isEmpty || sudanese.isEmpty || msa.isEmpty || english.isEmpty) {
        throw const DatabaseFailure(
          'Dictionary seed entry is missing required fields (id, sudanese, msa, english).',
        );
      }

      results.add(
        DictionaryEntry(
          externalId: id,
          sudaneseTerm: sudanese,
          msaEquivalent: msa,
          englishEquivalent: english,
          region: rawItem['region']?.toString().trim().isNotEmpty == true
              ? rawItem['region'].toString().trim()
              : 'عام',
          category: rawItem['category']?.toString().trim().isNotEmpty == true
              ? rawItem['category'].toString().trim()
              : 'general',
          exampleSudanese: rawItem['example_sudanese']?.toString(),
          isUserAdded: false,
          createdAt: now,
        ),
      );
    }
    return results;
  }
}
