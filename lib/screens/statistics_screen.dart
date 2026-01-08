import 'package:flutter/material.dart';
import 'package:app/app_theme.dart';
import 'package:app/sound_manager.dart';
import 'package:app/services/auth_service.dart';
import 'package:app/data/repositories/progress_repository.dart';
import 'package:app/data/models/test_progress.dart';
import 'general_provisions_screen.dart';    // п1. Общие положения
import 'driver_duties_screen.dart';         // п2. Общие обязанности водителя
import 'traffic_signals_screen.dart';       // п6. Сигналы светофора и регулировщика

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  final AuthService _authService = AuthService();
  final ProgressRepository _progressRepository = ProgressRepository();
  
  List<TestProgress> _allProgress = [];
  bool _isLoading = true;
  
  // Статистика по каждому предмету
  final Map<String, SubjectStats> _subjectStats = {};

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final currentUser = _authService.currentUser;
    if (currentUser == null) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    final progress = _progressRepository.getAllProgressForUser(currentUser.id);
    setState(() {
      _allProgress = progress;
      _calculateSubjectStats();
      _isLoading = false;
    });
  }

  /// Рассчитать статистику по каждому предмету
  void _calculateSubjectStats() {
    _subjectStats.clear();
    
    // Инициализируем статистику для всех предметов
    final subjects = ['general_provisions', 'driver_duties', 'traffic_signals'];
    for (var subject in subjects) {
      _subjectStats[subject] = SubjectStats();
    }
    
    // Собираем все записи по предметам
    for (var progress in _allProgress) {
      final subjectId = progress.subjectId;
      if (_subjectStats.containsKey(subjectId)) {
        _subjectStats[subjectId]!.addProgress(progress);
      }
    }
    
    // Рассчитываем итоговые значения
    for (var stats in _subjectStats.values) {
      stats.calculateFinalStats();
    }
  }

  /// Вычислить общий процент по всем вопросам ПДД
  double _calculateAverageProgress() {
    if (_allProgress.isEmpty) return 0.0;
    
    int totalCorrect = 0;
    int totalAttempted = 0;
    
    for (var subjectStats in _subjectStats.values) {
      totalCorrect += subjectStats.totalCorrectAnswers;
      totalAttempted += subjectStats.totalAttempts;
    }
    
    // Если еще не было попыток
    if (totalAttempted == 0) return 0.0;
    
    // Вычисляем средний процент правильных ответов
    return (totalCorrect / totalAttempted) * 100;
  }

  /// Получить мотивационный текст на основе среднего прогресса
  String _getMotivationalText(double average) {
    if (average < 50) {
      return 'Отличное время начать готовиться к экзамену!';
    } else if (average < 80) {
      return 'Хороший прогресс — продолжай изучать ПДД!';
    } else {
      return 'Ты почти готов к сдаче экзамена!';
    }
  }

  /// Получить уровень на основе процента
  String _getLevel(double percentage) {
    if (percentage < 40) {
      return 'Новичок';
    } else if (percentage < 70) {
      return 'Ученик';
    } else if (percentage < 90) {
      return 'Профи';
    } else {
      return 'Эксперт ПДД';
    }
  }

  /// Получить цвет уровня
  Color _getLevelColor(double percentage) {
    if (percentage < 40) {
      return Colors.grey;
    } else if (percentage < 70) {
      return Colors.blue;
    } else if (percentage < 90) {
      return Colors.orange;
    } else {
      return Colors.green;
    }
  }

  /// Конвертировать subjectId в русское название темы ПДД
  String _getSubjectName(String subjectId) {
    switch (subjectId) {
      case 'general_provisions':
        return 'Общие положения (п1)';
      case 'driver_duties':
        return 'Общие обязанности водителя (п2)';
      case 'traffic_signals':
        return 'Сигналы светофора и регулировщика (п6)';
      default:
        return subjectId;
    }
  }

  /// Получить описание для предмета
  String _getSubjectDescription(String subjectId) {
    switch (subjectId) {
      case 'general_provisions':
        return 'Основные понятия и термины ПДД';
      case 'driver_duties':
        return 'Обязанности и ответственность водителя';
      case 'traffic_signals':
        return 'Сигналы светофора и жесты регулировщика';
      default:
        return 'Тема ПДД';
    }
  }

  /// Получить экран темы ПДД для навигации
  Widget _getSubjectScreen(String subjectId) {
    switch (subjectId) {
      case 'general_provisions':
        return const GeneralProvisionsScreen();
      case 'driver_duties':
        return const DriverDutiesScreen();
      case 'traffic_signals':
        return const TrafficSignalsScreen();
      default:
        return const SizedBox();
    }
  }

  /// Форматировать дату
  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  /// Получить лучший результат теста по предмету
  TestProgress? _getBestTestForSubject(String subjectId) {
    final stats = _subjectStats[subjectId];
    if (stats == null || stats.allTests.isEmpty) return null;
    
    return stats.allTests.reduce((a, b) => 
      a.percentage > b.percentage ? a : b
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = _authService.currentUser;

    if (currentUser == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            'Твоя статистика',
            style: TextStyle(
              fontFamily: 'Klyakson',
              fontSize: 24,
              color: Color.fromARGB(255, 31, 30, 38),
            ),
          ),
          centerTitle: true,
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: const IconThemeData(color: Color.fromARGB(255, 31, 30, 38)),
        ),
        body: Container(
          decoration: AppTheme.paperBackground,
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Card(
                  color: Colors.white.withOpacity(0.9),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Text(
                      'Для просмотра статистики необходимо войти в систему',
                      style: const TextStyle(
                        fontFamily: 'Klyakson',
                        fontSize: 16,
                        color: Color.fromARGB(255, 31, 30, 38),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            'Твоя статистика',
            style: TextStyle(
              fontFamily: 'Klyakson',
              fontSize: 24,
              color: Color.fromARGB(255, 31, 30, 38),
            ),
          ),
          centerTitle: true,
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: const IconThemeData(color: Color.fromARGB(255, 31, 30, 38)),
        ),
        body: Container(
          decoration: AppTheme.paperBackground,
          child: SafeArea(
            child: const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  Color.fromARGB(255, 31, 30, 38),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final averageProgress = _calculateAverageProgress();
    // Только темы ПДД
    final subjects = ['general_provisions', 'driver_duties', 'traffic_signals'];

    // Вычисляем общую статистику
    int totalAttempts = 0;
    int totalCorrectAnswers = 0;
    
    for (var subjectId in subjects) {
      final stats = _subjectStats[subjectId];
      if (stats != null) {
        totalAttempts += stats.totalAttempts;
        totalCorrectAnswers += stats.totalCorrectAnswers;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Твоя статистика',
          style: TextStyle(
            fontFamily: 'Klyakson',
            fontSize: 24,
            color: Color.fromARGB(255, 31, 30, 38),
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color.fromARGB(255, 31, 30, 38)),
      ),
      body: Container(
        decoration: AppTheme.paperBackground,
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: _loadProgress,
            color: const Color.fromARGB(255, 31, 30, 38),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Общая статистика (убрана карточка среднего результата)
                  Card(
                    color: Colors.white.withOpacity(0.9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Общая статистика по ПДД',
                            style: TextStyle(
                              fontFamily: 'Klyakson',
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color.fromARGB(255, 31, 30, 38),
                            ),
                          ),
                          const SizedBox(height: 12),
                          
                          // Показатели (убрано отображение среднего результата)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildStatItem(
                                'Всего тестов',
                                totalAttempts.toString(),
                                Icons.assignment,
                              ),
                              _buildStatItem(
                                'Правильных ответов',
                                totalCorrectAnswers.toString(),
                                Icons.check_circle,
                              ),
                              // Убрана третья колонка со средним результатом
                            ],
                          ),
                          
                          const SizedBox(height: 12),
                          
                          // Прогресс бар
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: averageProgress / 100,
                              minHeight: 20,
                              backgroundColor: Colors.grey[200],
                              valueColor: AlwaysStoppedAnimation<Color>(
                                averageProgress < 50
                                    ? Colors.orange
                                    : averageProgress < 80
                                        ? Colors.blue
                                        : Colors.green,
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 8),
                          
                          // Мотивационный текст
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _getMotivationalText(averageProgress),
                              style: const TextStyle(
                                fontFamily: 'Klyakson',
                                fontSize: 14,
                                fontStyle: FontStyle.italic,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Карточки тем ПДД
                  ...subjects.map((subjectId) {
                    final stats = _subjectStats[subjectId];
                    final hasData = stats != null && stats.totalAttempts > 0;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _buildSubjectCard(subjectId, stats, hasData),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(
          icon,
          color: const Color.fromARGB(255, 31, 30, 38),
          size: 24,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Klyakson',
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color.fromARGB(255, 31, 30, 38),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Klyakson',
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildSubjectCard(String subjectId, SubjectStats? stats, bool hasData) {
    final subjectName = _getSubjectName(subjectId);
    final description = _getSubjectDescription(subjectId);
    final percentage = stats?.averagePercentage ?? 0.0;
    final bestTest = hasData ? _getBestTestForSubject(subjectId) : null;

    return Card(
      color: Colors.white.withOpacity(0.9),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: const Color.fromARGB(255, 31, 30, 38),
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Заголовок и описание
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subjectName,
                        style: const TextStyle(
                          fontFamily: 'Klyakson',
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(255, 31, 30, 38),
                        ),
                      ),
                      Text(
                        description,
                        style: const TextStyle(
                          fontFamily: 'Klyakson',
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                // Количество тестов
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 31, 30, 38).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    hasData ? '${stats!.totalAttempts} тест(ов)' : '0 тестов',
                    style: const TextStyle(
                      fontFamily: 'Klyakson',
                      fontSize: 12,
                      color: Color.fromARGB(255, 31, 30, 38),
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            if (hasData) ...[
              // Основная статистика
              Row(
                children: [
                  // Круговой индикатор
                  SizedBox(
                    width: 80,
                    height: 80,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: percentage / 100,
                          strokeWidth: 8,
                          backgroundColor: Colors.grey[200],
                          valueColor: AlwaysStoppedAnimation<Color>(
                            _getLevelColor(percentage),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${percentage.toStringAsFixed(0)}%',
                              style: const TextStyle(
                                fontFamily: 'Klyakson',
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color.fromARGB(255, 31, 30, 38),
                              ),
                            ),
                            Text(
                              'средний',
                              style: TextStyle(
                                fontFamily: 'Klyakson',
                                fontSize: 10,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(width: 20),
                  
                  // Детальная статистика
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Уровень
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _getLevelColor(percentage).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _getLevelColor(percentage),
                              width: 1.5,
                            ),
                          ),
                          child: Text(
                            _getLevel(percentage),
                            style: TextStyle(
                              fontFamily: 'Klyakson',
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: _getLevelColor(percentage),
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 8),
                        
                        // Лучший результат
                        if (bestTest != null)
                          Row(
                            children: [
                              Icon(
                                Icons.emoji_events,
                                color: Colors.orange[700],
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Лучший: ${bestTest.percentage.toStringAsFixed(0)}%',
                                style: const TextStyle(
                                  fontFamily: 'Klyakson',
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '(${_formatDate(bestTest.updatedAt)})',
                                style: TextStyle(
                                  fontFamily: 'Klyakson',
                                  fontSize: 10,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        
                        const SizedBox(height: 4),
                        
                        // Всего ответов
                        Text(
                          'Правильных ответов: ${stats!.totalCorrectAnswers} из ${stats.totalAttempts}',
                          style: const TextStyle(
                            fontFamily: 'Klyakson',
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        
                        // Последний тест
                        if (stats.lastAttempt != null)
                          Text(
                            'Последний тест: ${_formatDate(stats.lastAttempt!)}',
                            style: const TextStyle(
                              fontFamily: 'Klyakson',
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ] else
              // Если нет данных
              Container(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.assignment_late,
                        size: 40,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Тесты ещё не проходились',
                        style: TextStyle(
                          fontFamily: 'Klyakson',
                          fontSize: 14,
                          color: Colors.grey[600],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            
            const SizedBox(height: 16),
            
            // Кнопка улучшить результат
            Container(
              height: 50,
              decoration: BoxDecoration(
                image: const DecorationImage(
                  image: AssetImage('assets/images/handwritten_button.png'),
                  fit: BoxFit.fill,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: TextButton(
                onPressed: () {
                  SoundManager.playPenClick();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => _getSubjectScreen(subjectId),
                    ),
                  );
                },
                style: TextButton.styleFrom(
                  foregroundColor: const Color.fromARGB(255, 31, 30, 38),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Center(
                  child: Text(
                    hasData ? 'Улучшить результат' : 'Начать обучение',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Klyakson',
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Класс для хранения статистики по предмету
class SubjectStats {
  List<TestProgress> allTests = [];
  int totalAttempts = 0;
  int totalCorrectAnswers = 0;
  double averagePercentage = 0.0;
  DateTime? lastAttempt;

  void addProgress(TestProgress progress) {
    allTests.add(progress);
    totalAttempts += progress.totalQuestions;
    totalCorrectAnswers += progress.correctAnswers;
    
    // Обновляем последнюю попытку
    if (lastAttempt == null || progress.updatedAt.isAfter(lastAttempt!)) {
      lastAttempt = progress.updatedAt;
    }
  }

  void calculateFinalStats() {
    if (allTests.isEmpty) return;
    
    // Вычисляем средний процент по всем тестам
    final totalPercentage = allTests.fold<double>(
      0.0,
      (sum, progress) => sum + progress.percentage,
    );
    
    averagePercentage = totalPercentage / allTests.length;
  }
}