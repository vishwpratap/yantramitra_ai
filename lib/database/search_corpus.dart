/// Single lowercase blob for efficient token `LIKE` matching (one column per OR).
String buildSearchCorpus({
  required String titleEn,
  required String titleMr,
  required String descriptionEn,
  required String descriptionMr,
  required String keywordsEn,
  required String keywordsMr,
}) {
  return [
    titleEn,
    titleMr,
    descriptionEn,
    descriptionMr,
    keywordsEn,
    keywordsMr,
  ].join(' ').toLowerCase();
}

String buildSearchCorpusFromRow(Map<String, dynamic> row) {
  return buildSearchCorpus(
    titleEn: row['titleEn'] as String? ?? '',
    titleMr: row['titleMr'] as String? ?? '',
    descriptionEn: row['descriptionEn'] as String? ?? '',
    descriptionMr: row['descriptionMr'] as String? ?? '',
    keywordsEn: row['keywordsEn'] as String? ?? '',
    keywordsMr: row['keywordsMr'] as String? ?? '',
  );
}
