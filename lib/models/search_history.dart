class SearchHistory {
  final int? id;
  final String query;
  final int problemId;
  final String timestamp;

  SearchHistory({
    this.id,
    required this.query,
    required this.problemId,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'query': query,
      'problemId': problemId,
      'timestamp': timestamp,
    };
  }

  factory SearchHistory.fromMap(Map<String, dynamic> map) {
    return SearchHistory(
      id: map['id'],
      query: map['query'],
      problemId: map['problemId'],
      timestamp: map['timestamp'],
    );
  }
}
