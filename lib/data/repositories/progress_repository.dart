import 'package:hive/hive.dart';
import 'package:app/data/database/app_database.dart';
import 'package:app/data/models/test_progress.dart';

class ProgressRepository {
  final Box _box = AppDatabase.progressBox;

  /// Сохранить результат теста
  /// Используем комбинацию userId + subjectId + progress.id как ключ
  Future<void> saveProgress(TestProgress progress) async {
    final key = '${progress.userId}_${progress.subjectId}_${progress.id}';
    await _box.put(key, progress.toMap());
  }

  /// Получить конкретный результат теста по ID прогресса
  TestProgress? getProgressById(String userId, String subjectId, String progressId) {
    final key = '${userId}_${subjectId}_$progressId';
    final progressData = _box.get(key);
    if (progressData != null) {
      return TestProgress.fromMap(Map<String, dynamic>.from(progressData as Map));
    }
    return null;
  }

  /// Получить последний результат для пользователя, предмета и конкретного теста
  TestProgress? getLastProgress(String userId, String subjectId, String testId) {
    final key = '${userId}_${subjectId}_$testId';
    final progressData = _box.get(key);
    if (progressData != null) {
      return TestProgress.fromMap(Map<String, dynamic>.from(progressData as Map));
    }
    return null;
  }

  /// Получить все результаты для пользователя
  List<TestProgress> getAllProgressForUser(String userId) {
    final allProgress = <TestProgress>[];
    for (var key in _box.keys) {
      final keyString = key.toString();
      if (keyString.startsWith('${userId}_')) {
        final progressData = _box.get(key);
        if (progressData != null) {
          allProgress.add(
            TestProgress.fromMap(Map<String, dynamic>.from(progressData as Map)),
          );
        }
      }
    }
    return allProgress;
  }

  /// Получить все результаты для пользователя и предмета
  List<TestProgress> getAllProgressForSubject(String userId, String subjectId) {
    final progressList = <TestProgress>[];
    for (var key in _box.keys) {
      final keyString = key.toString();
      // Ищем ключи, которые начинаются с userId_subjectId_
      if (keyString.startsWith('${userId}_${subjectId}_')) {
        final progressData = _box.get(key);
        if (progressData != null) {
          progressList.add(
            TestProgress.fromMap(Map<String, dynamic>.from(progressData as Map)),
          );
        }
      }
    }
    return progressList;
  }

  /// Получить средний прогресс по всем тестам предмета
  double getAverageProgressForSubject(String userId, String subjectId) {
    final progressList = getAllProgressForSubject(userId, subjectId);
    if (progressList.isEmpty) return 0.0;
    
    final totalPercentage = progressList.fold<double>(
      0.0,
      (sum, progress) => sum + progress.percentage,
    );
    
    return totalPercentage / progressList.length;
  }

  /// Получить статистику по предмету
  Map<String, dynamic> getSubjectStats(String userId, String subjectId) {
    final progressList = getAllProgressForSubject(userId, subjectId);
    
    if (progressList.isEmpty) {
      return {
        'totalTests': 0,
        'averageScore': 0.0,
        'bestScore': 0.0,
        'lastAttempt': null,
      };
    }
    
    final sortedByDate = progressList.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    
    final bestScore = progressList.fold<double>(
      0.0,
      (max, progress) => progress.percentage > max ? progress.percentage : max,
    );
    
    return {
      'totalTests': progressList.length,
      'averageScore': getAverageProgressForSubject(userId, subjectId),
      'bestScore': bestScore,
      'lastAttempt': sortedByDate.first.updatedAt,
      'progressList': progressList,
    };
  }

  /// Удалить конкретный прогресс теста
  Future<void> deleteProgress(String userId, String subjectId, String progressId) async {
    final key = '${userId}_${subjectId}_$progressId';
    await _box.delete(key);
  }

  /// Удалить все прогрессы по предмету
  Future<void> deleteAllProgressForSubject(String userId, String subjectId) async {
    final keysToDelete = <String>[];
    
    for (var key in _box.keys) {
      final keyString = key.toString();
      if (keyString.startsWith('${userId}_${subjectId}_')) {
        keysToDelete.add(keyString);
      }
    }
    
    await _box.deleteAll(keysToDelete);
  }

  /// Проверить существует ли прогресс для конкретного теста
  bool hasProgressForTest(String userId, String subjectId, String testId) {
    final key = '${userId}_${subjectId}_$testId';
    return _box.containsKey(key);
  }

  /// Получить все уникальные ID тестов для пользователя и предмета
  List<String> getTestIdsForSubject(String userId, String subjectId) {
    final testIds = <String>[];
    final seenIds = <String>{};
    
    for (var key in _box.keys) {
      final keyString = key.toString();
      if (keyString.startsWith('${userId}_${subjectId}_')) {
        // Извлекаем testId из ключа (последняя часть после последнего _)
        final parts = keyString.split('_');
        if (parts.length >= 3) {
          final testId = parts.sublist(2).join('_'); // Объединяем все части после второго _
          if (!seenIds.contains(testId)) {
            seenIds.add(testId);
            testIds.add(testId);
          }
        }
      }
    }
    
    return testIds;
  }
}