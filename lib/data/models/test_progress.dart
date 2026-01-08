class TestProgress {
  final String id; // Уникальный идентификатор теста/прогресса
  final String userId;
  final String subjectId; 
  final int correctAnswers;
  final int totalQuestions;
  final DateTime updatedAt;

  TestProgress({
    required this.id,
    required this.userId,
    required this.subjectId,
    required this.correctAnswers,
    required this.totalQuestions,
    required this.updatedAt,
  });

  double get percentage => totalQuestions > 0 
      ? (correctAnswers / totalQuestions * 100) 
      : 0.0;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'subjectId': subjectId,
      'correctAnswers': correctAnswers,
      'totalQuestions': totalQuestions,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory TestProgress.fromMap(Map<String, dynamic> map) {
    return TestProgress(
      id: map['id'] as String,
      userId: map['userId'] as String,
      subjectId: map['subjectId'] as String,
      correctAnswers: map['correctAnswers'] as int,
      totalQuestions: map['totalQuestions'] as int,
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }
}