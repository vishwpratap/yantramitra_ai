/// Splits user input into meaningful tokens for OR-style SQL search and scoring.
/// Supports Latin words and Devanagari (e.g. Marathi) script.
List<String> extractSearchTokens(String query, {int maxTokens = 15}) {
  final raw = query.trim();
  if (raw.isEmpty) return [];

  final re = RegExp(r'[\w\u0900-\u097f]+', unicode: true);
  var tokens = re
      .allMatches(raw)
      .map((m) => m.group(0)!)
      .where((t) => t.length >= 2)
      .toList();

  if (tokens.isEmpty && raw.length >= 2) {
    tokens = [raw];
  }

  final seen = <String>{};
  final out = <String>[];
  for (final t in tokens) {
    final key = t.toLowerCase();
    if (seen.contains(key)) continue;
    seen.add(key);
    out.add(t);
    if (out.length >= maxTokens) break;
  }
  return out;
}
