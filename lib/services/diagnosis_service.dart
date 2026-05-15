import '../models/problem.dart';
import '../database/database_helper.dart';
import '../utils/search_tokens.dart';

/// One possible diagnosis with a relevance score (higher is stronger).
class DiagnosisCandidate {
  final Problem problem;
  final int score;

  DiagnosisCandidate({required this.problem, required this.score});
}

/// Result of running the matcher over the local knowledge base.
class DiagnosisOutcome {
  /// Top matches after scoring, sorted by score descending (capped).
  final List<DiagnosisCandidate> candidates;

  /// When [candidates] is empty, user-facing explanation.
  final String? emptyMessage;

  const DiagnosisOutcome({
    required this.candidates,
    this.emptyMessage,
  });
}

class DiagnosisService {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  static const int _maxCandidates = 8;

  Future<DiagnosisOutcome> diagnoseWithCandidates(
    String query,
    String language,
  ) async {
    final problems = await _dbHelper.searchProblems(query);
    if (problems.isEmpty) {
      return DiagnosisOutcome(
        candidates: [],
        emptyMessage: language == 'mr'
            ? 'कोणतेही समस्या सापडली नाही. कृपया वेगळे शब्द वापरून पहा.'
            : 'No matching problem found. Please try different keywords.',
      );
    }

    final scored = <DiagnosisCandidate>[];
    for (final problem in problems) {
      final score = _scoreProblem(query, problem);
      scored.add(DiagnosisCandidate(problem: problem, score: score));
    }
    scored.sort((a, b) => b.score.compareTo(a.score));

    final capped = scored.take(_maxCandidates).toList();
    return DiagnosisOutcome(candidates: capped);
  }

  int _scoreProblem(String query, Problem problem) {
    final tokens = extractSearchTokens(query);
    if (tokens.isEmpty) return 0;

    final blob = [
      problem.titleEn,
      problem.titleMr,
      problem.keywordsEn,
      problem.keywordsMr,
      problem.descriptionEn,
      problem.descriptionMr,
    ].join(' ').toLowerCase();

    var score = 0;
    final q = query.trim();
    if (q.length >= 3) {
      final qLower = q.toLowerCase();
      if (blob.contains(qLower)) {
        score += 28;
      }
    }

    for (final token in tokens) {
      final t = token.toLowerCase();
      if (t.length < 2) continue;
      if (blob.contains(t)) {
        score += 12;
      }
    }

    return score;
  }
}
