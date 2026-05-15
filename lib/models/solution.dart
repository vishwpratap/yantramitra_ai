class Solution {
  final int id;
  final int problemId;
  final String stepEn;
  final String stepMr;
  final int stepOrder;

  Solution({
    required this.id,
    required this.problemId,
    required this.stepEn,
    required this.stepMr,
    required this.stepOrder,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'problemId': problemId,
      'stepEn': stepEn,
      'stepMr': stepMr,
      'stepOrder': stepOrder,
    };
  }

  factory Solution.fromMap(Map<String, dynamic> map) {
    return Solution(
      id: map['id'],
      problemId: map['problemId'],
      stepEn: map['stepEn'],
      stepMr: map['stepMr'],
      stepOrder: map['stepOrder'],
    );
  }

  String getStep(String language) {
    return language == 'mr' ? stepMr : stepEn;
  }
}
