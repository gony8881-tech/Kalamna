import 'dart:convert';
import 'package:crypto/crypto.dart';

/// أدوات مساعدة عامة للتحقق من النصوص والتجزئة الأمنية
abstract final class AppValidators {
  static bool isNonEmptyText(String value) => value.trim().isNotEmpty;

  static String sha256FromBytes(List<int> bytes) =>
      sha256.convert(bytes).toString();

  static String sha256FromUtf8(String text) =>
      sha256.convert(utf8.encode(text)).toString();
}
