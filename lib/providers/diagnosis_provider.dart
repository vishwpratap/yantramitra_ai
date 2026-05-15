import 'package:flutter/foundation.dart';
import '../models/problem.dart';
import '../models/solution.dart';
import '../services/diagnosis_service.dart';
import '../services/diagnostic_decision_tree_engine.dart';
import '../database/database_helper.dart';
import '../models/search_history.dart';

class DiagnosisProvider with ChangeNotifier {
  final DiagnosisService _diagnosisService = DiagnosisService();
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final DiagnosticDecisionTreeEngine _treeEngine =
      const DiagnosticDecisionTreeEngine();

  Problem? _currentProblem;
  List<Solution> _currentSolutions = [];
  List<DiagnosisCandidate> _candidates = [];
  bool _isDiagnosing = false;
  String? _errorMessage;
  String? _infoMessage;
  String? _categoryFilter;
  String _lastQuery = '';
  DecisionTreePlan? _treePlan;
  int _treeQuestionIndex = 0;
  final Map<int, int> _treeScoreByProblemId = <int, int>{};

  Problem? get currentProblem => _currentProblem;
  List<Solution> get currentSolutions => _currentSolutions;
  List<DiagnosisCandidate> get diagnosisCandidates => _candidates;
  String? get diagnosisInfoMessage => _infoMessage;
  String? get categoryFilter => _categoryFilter;
  bool get isDiagnosing => _isDiagnosing;
  String? get errorMessage => _errorMessage;
  String get lastQuery => _lastQuery;
  DecisionTreePlan? get decisionTreePlan => _treePlan;
  int get decisionTreeQuestionIndex => _treeQuestionIndex;
  bool get hasDecisionTree =>
      _treePlan != null && _treeQuestionIndex < _treePlan!.questions.length;
  int get decisionTreeQuestionCount => _treePlan?.questions.length ?? 0;
  String? currentDecisionQuestion(String language) {
    if (!hasDecisionTree) return null;
    return _treePlan!.questions[_treeQuestionIndex].text(language);
  }

  /// Candidates visible with optional category filter (order preserved).
  List<DiagnosisCandidate> get visibleCandidates {
    if (_categoryFilter == null) {
      return List<DiagnosisCandidate>.unmodifiable(_candidates);
    }
    return _candidates
        .where((c) => c.problem.category == _categoryFilter)
        .toList();
  }

  /// Distinct categories among current candidates (stable order).
  List<String> get candidateCategories {
    final seen = <String>{};
    final out = <String>[];
    for (final c in _candidates) {
      if (seen.add(c.problem.category)) {
        out.add(c.problem.category);
      }
    }
    return out;
  }

  set currentProblem(Problem? problem) {
    _currentProblem = problem;
  }

  set currentSolutions(List<Solution> solutions) {
    _currentSolutions = solutions;
  }

  set lastQuery(String query) {
    _lastQuery = query;
  }

  void setCategoryFilter(String? category) {
    if (_categoryFilter == category) return;
    _categoryFilter = category;
    notifyListeners();
  }

  Future<void> diagnose(String query, String language) async {
    _isDiagnosing = true;
    _errorMessage = null;
    _infoMessage = null;
    _categoryFilter = null;
    _treePlan = null;
    _treeQuestionIndex = 0;
    _treeScoreByProblemId.clear();
    _lastQuery = query;
    notifyListeners();

    try {
      final outcome =
          await _diagnosisService.diagnoseWithCandidates(query, language);

      if (outcome.candidates.isEmpty) {
        _candidates = [];
        _currentProblem = null;
        _currentSolutions = [];
        _errorMessage = outcome.emptyMessage ??
            (language == 'mr'
                ? 'कोणतेही समस्या सापडली नाही.'
                : 'No matching problem found.');
        return;
      }

      _candidates = List<DiagnosisCandidate>.from(outcome.candidates)
        ..sort((a, b) => b.score.compareTo(a.score));

      for (final c in _candidates) {
        _treeScoreByProblemId[c.problem.id] = c.score;
      }

      _infoMessage = _buildInfoMessage(_candidates, language);
      _treePlan = _treeEngine.buildPlan(query: query, candidates: _candidates);
      _treeQuestionIndex = 0;

      final sorted = _candidates;
      final shouldAutoSelect = _treePlan == null &&
          sorted.first.score >= 10 &&
          (sorted.length == 1 ||
              sorted.first.score - sorted[1].score >= 8);

      if (shouldAutoSelect) {
        await _applySelection(sorted.first.problem, query, recordHistory: true);
      } else {
        _currentProblem = null;
        _currentSolutions = [];
      }
    } catch (e) {
      _errorMessage = language == 'mr'
          ? 'त्रुटी आली: $e'
          : 'Error occurred: $e';
      _currentProblem = null;
      _currentSolutions = [];
      _candidates = [];
    } finally {
      _isDiagnosing = false;
      notifyListeners();
    }
  }

  Future<void> answerDecisionQuestion(
    DecisionAnswer answer,
    String language,
  ) async {
    if (!hasDecisionTree) return;
    final signal = _treePlan!.questions[_treeQuestionIndex].signal;

    final rescored = <DiagnosisCandidate>[];
    for (final c in _candidates) {
      final current = _treeScoreByProblemId[c.problem.id] ?? c.score;
      final delta = _treeEngine.scoreDelta(
        problem: c.problem,
        signal: signal,
        answer: answer,
      );
      final next = current + delta;
      _treeScoreByProblemId[c.problem.id] = next;
      rescored.add(DiagnosisCandidate(problem: c.problem, score: next));
    }
    rescored.sort((a, b) => b.score.compareTo(a.score));
    _candidates = rescored;

    _treeQuestionIndex += 1;
    final done = _treeQuestionIndex >= (_treePlan?.questions.length ?? 0);
    if (done && _candidates.isNotEmpty) {
      _treePlan = null;
      _treeQuestionIndex = 0;
      await _applySelection(_candidates.first.problem, _lastQuery, recordHistory: true);
      notifyListeners();
      return;
    }

    _infoMessage = done
        ? null
        : (language == 'mr'
            ? 'अधिक अचूकतेसाठी पुढील प्रश्नाचे उत्तर द्या.'
            : 'Answer the next question for a more accurate diagnosis.');
    notifyListeners();
  }

  String? _buildInfoMessage(List<DiagnosisCandidate> sorted, String language) {
    if (sorted.isEmpty) return null;
    final first = sorted.first.score;
    final second = sorted.length > 1 ? sorted[1].score : 0;

    if (first >= 10 &&
        (sorted.length == 1 || first - second >= 8)) {
      return null;
    }

    if (first < 10) {
      return language == 'mr'
          ? 'निश्चित जुळणी मिळाली नाही. खालील यादीतून जवळची समस्या निवडा किंवा अधिक शब्द लिहा.'
          : 'No strong automatic match. Pick the closest problem below, or add more keywords and search again.';
    }

    return language == 'mr'
        ? 'अनेक जुळण्या शक्य आहेत. आपल्या यंत्राशी कोणती सर्वाधिक जुळते ते निवडा.'
        : 'Several issues may fit. Tap the one that best matches your machinery.';
  }

  Future<void> selectCandidate(Problem problem) async {
    await _applySelection(problem, _lastQuery, recordHistory: true);
    notifyListeners();
  }

  /// Opens a saved history entry without re-running scoring (avoids wrong match).
  Future<void> openHistoryItem(int problemId, String query, String language) async {
    _isDiagnosing = true;
    _errorMessage = null;
    _infoMessage = null;
    _categoryFilter = null;
    _treePlan = null;
    _treeQuestionIndex = 0;
    _treeScoreByProblemId.clear();
    notifyListeners();

    try {
      final problem = await _dbHelper.getProblemById(problemId);
      if (problem == null) {
        _currentProblem = null;
        _currentSolutions = [];
        _candidates = [];
        _errorMessage = language == 'mr'
            ? 'समस्या सापडली नाही.'
            : 'Problem not found.';
        return;
      }
      _lastQuery = query;
      await _applySelection(problem, query, recordHistory: false);
    } catch (e) {
      _errorMessage = language == 'mr'
          ? 'त्रुटी आली: $e'
          : 'Error occurred: $e';
      _currentProblem = null;
      _currentSolutions = [];
      _candidates = [];
    } finally {
      _isDiagnosing = false;
      notifyListeners();
    }
  }

  Future<void> _applySelection(
    Problem problem,
    String queryForHistory, {
    required bool recordHistory,
  }) async {
    _currentProblem = problem;
    _currentSolutions = await _dbHelper.getSolutionsByProblemId(problem.id);
    _candidates = [];
    _infoMessage = null;

    if (recordHistory) {
      final history = SearchHistory(
        query: queryForHistory,
        problemId: problem.id,
        timestamp: DateTime.now().toIso8601String(),
      );
      await _dbHelper.addSearchHistory(history);
    }
  }

  void clearDiagnosis() {
    _currentProblem = null;
    _currentSolutions = [];
    _candidates = [];
    _errorMessage = null;
    _infoMessage = null;
    _categoryFilter = null;
    _treePlan = null;
    _treeQuestionIndex = 0;
    _treeScoreByProblemId.clear();
    _lastQuery = '';
    notifyListeners();
  }
}
