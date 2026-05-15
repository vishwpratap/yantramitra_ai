import 'package:flutter/foundation.dart';
import '../models/search_history.dart';
import '../models/problem.dart';
import '../database/database_helper.dart';

class HistoryProvider with ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<SearchHistory> _history = [];
  bool _isLoading = false;

  List<SearchHistory> get history => _history;
  bool get isLoading => _isLoading;

  Future<void> loadHistory() async {
    _isLoading = true;
    notifyListeners();

    try {
      _history = await _dbHelper.getSearchHistory();
    } catch (e) {
      _history = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> clearHistory() async {
    try {
      await _dbHelper.clearSearchHistory();
      _history = [];
      notifyListeners();
    } catch (e) {
      // Handle error
    }
  }

  Future<Problem?> getProblemForHistory(SearchHistory item) async {
    return await _dbHelper.getProblemById(item.problemId);
  }
}
