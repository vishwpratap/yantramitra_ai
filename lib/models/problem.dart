class Problem {
  final int id;
  final String titleEn;
  final String titleMr;
  final String descriptionEn;
  final String descriptionMr;
  final String keywordsEn;
  final String keywordsMr;
  final String severity; // 'green', 'orange', 'red'
  final String category;
  /// Lowercase blob for DB search; optional for older rows until migration.
  final String searchCorpus;
  final String requiredMaterialsEn;
  final String requiredMaterialsMr;

  Problem({
    required this.id,
    required this.titleEn,
    required this.titleMr,
    required this.descriptionEn,
    required this.descriptionMr,
    required this.keywordsEn,
    required this.keywordsMr,
    required this.severity,
    required this.category,
    this.searchCorpus = '',
    this.requiredMaterialsEn = '',
    this.requiredMaterialsMr = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titleEn': titleEn,
      'titleMr': titleMr,
      'descriptionEn': descriptionEn,
      'descriptionMr': descriptionMr,
      'keywordsEn': keywordsEn,
      'keywordsMr': keywordsMr,
      'severity': severity,
      'category': category,
      'searchCorpus': searchCorpus,
      'requiredMaterialsEn': requiredMaterialsEn,
      'requiredMaterialsMr': requiredMaterialsMr,
    };
  }

  factory Problem.fromMap(Map<String, dynamic> map) {
    return Problem(
      id: map['id'],
      titleEn: map['titleEn'],
      titleMr: map['titleMr'],
      descriptionEn: map['descriptionEn'],
      descriptionMr: map['descriptionMr'],
      keywordsEn: map['keywordsEn'],
      keywordsMr: map['keywordsMr'],
      severity: map['severity'],
      category: map['category'],
      searchCorpus: map['searchCorpus'] as String? ?? '',
      requiredMaterialsEn: map['requiredMaterialsEn'] as String? ?? '',
      requiredMaterialsMr: map['requiredMaterialsMr'] as String? ?? '',
    );
  }

  String getTitle(String language) {
    return language == 'mr' ? titleMr : titleEn;
  }

  String getDescription(String language) {
    return language == 'mr' ? descriptionMr : descriptionEn;
  }

  String getKeywords(String language) {
    return language == 'mr' ? keywordsMr : keywordsEn;
  }

  String getRequiredMaterials(String language) {
    return language == 'mr' ? requiredMaterialsMr : requiredMaterialsEn;
  }
}
