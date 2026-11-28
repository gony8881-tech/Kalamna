/// كيان مدخلة في قاموس التعبيرات السودانية
class DictionaryEntry {
  final int? id;
  final String externalId;
  final String sudaneseTerm;
  final String msaEquivalent;
  final String englishEquivalent;
  final String region;
  final String category;
  final String? exampleSudanese;
  final bool isUserAdded;
  final DateTime createdAt;

  const DictionaryEntry({
    this.id,
    required this.externalId,
    required this.sudaneseTerm,
    required this.msaEquivalent,
    required this.englishEquivalent,
    required this.region,
    required this.category,
    this.exampleSudanese,
    this.isUserAdded = false,
    required this.createdAt,
  });
}
