import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../sound_manager.dart';
import '../services/auth_service.dart';
import '../data/repositories/progress_repository.dart';
import '../data/models/test_progress.dart';

class TestScreen extends StatefulWidget {
  final String subject;
  final List<dynamic> tasks;
  final bool isRandom;
  final String testId; // Обязательный ID теста

  const TestScreen({
    super.key,
    required this.subject,
    required this.tasks,
    this.isRandom = false,
    required this.testId, // Теперь обязательный параметр
  });

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  late List<TextEditingController> _controllers;
  late List<bool> _isCorrect;
  bool _testCompleted = false;
  int _correctAnswers = 0;
  final AuthService _authService = AuthService();
  final ProgressRepository _progressRepository = ProgressRepository();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      widget.tasks.length,
      (index) => TextEditingController(),
    );
    _isCorrect = List.filled(widget.tasks.length, false);
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    _scrollController.dispose();
    super.dispose();
  }

  String _getSubjectId(String subjectName) {
    switch (subjectName.toLowerCase()) {
      case 'общие положения':
        return 'general_provisions';
      case 'общие обязанности водителя':
        return 'driver_duties';
      case 'сигналы светофора и регулировщика':
        return 'traffic_signals';
      default:
        return subjectName.toLowerCase().replaceAll(' ', '_');
    }
  }

  Future<void> _checkAnswers() async {
    int correct = 0;
    for (int i = 0; i < widget.tasks.length; i++) {
      final userAnswer = _controllers[i].text.trim();
      final correctAnswer = widget.tasks[i].answer.trim();
      _isCorrect[i] = userAnswer == correctAnswer;
      if (_isCorrect[i]) correct++;
    }

    setState(() {
      _correctAnswers = correct;
      _testCompleted = true;
    });

    if (!widget.isRandom) {
      final currentUser = _authService.currentUser;
      if (currentUser != null) {
        try {
          final progress = TestProgress(
            id: widget.testId, // Используем переданный ID теста
            userId: currentUser.id,
            subjectId: _getSubjectId(widget.subject),
            correctAnswers: correct,
            totalQuestions: widget.tasks.length,
            updatedAt: DateTime.now(),
          );
          await _progressRepository.saveProgress(progress);
        } catch (e) {
          debugPrint('Ошибка при сохранении прогресса: $e');
        }
      }
    } else {
      // Для случайных тестов можно использовать специальный ID или не сохранять
      debugPrint('Результат случайного теста: $correct из ${widget.tasks.length}');
      debugPrint('ID случайного теста: ${widget.testId}');
    }

    // Показываем модальное окно с результатами
    _showResultsDialog();
  }

  void _showResultsDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black54,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(20),
          child: Center(
            child: SingleChildScrollView(
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxWidth: 500),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color.fromARGB(255, 31, 30, 38),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Заголовок
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 31, 30, 38),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(14),
                          topRight: Radius.circular(14),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'Результаты теста',
                          style: TextStyle(
                            fontFamily: 'Klyakson',
                            fontSize: 24,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    
                    // Содержимое
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          // Иконка результата
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _correctAnswers == widget.tasks.length
                                  ? Colors.green[100]
                                  : _correctAnswers >= widget.tasks.length * 0.7
                                      ? Colors.orange[100]
                                      : Colors.red[100],
                              border: Border.all(
                                color: _correctAnswers == widget.tasks.length
                                    ? Colors.green
                                    : _correctAnswers >= widget.tasks.length * 0.7
                                        ? Colors.orange
                                        : Colors.red,
                                width: 3,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                '${(_correctAnswers / widget.tasks.length * 100).toInt()}%',
                                style: TextStyle(
                                  fontFamily: 'Klyakson',
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: _correctAnswers == widget.tasks.length
                                      ? Colors.green[800]
                                      : _correctAnswers >= widget.tasks.length * 0.7
                                          ? Colors.orange[800]
                                          : Colors.red[800],
                                ),
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 20),
                          
                          // ID теста (для отладки, можно убрать в релизе)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey),
                            ),
                            child: Text(
                              'ID: ${widget.testId}',
                              style: TextStyle(
                                fontFamily: 'Klyakson',
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 10),
                          
                          // Основная статистика
                          Text(
                            'Правильных ответов:',
                            style: TextStyle(
                              fontFamily: 'Klyakson',
                              fontSize: 18,
                              color: Colors.grey[700],
                            ),
                          ),
                          
                          const SizedBox(height: 8),
                          
                          Text(
                            '$_correctAnswers из ${widget.tasks.length}',
                            style: TextStyle(
                              fontFamily: 'Klyakson',
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: const Color.fromARGB(255, 31, 30, 38),
                            ),
                          ),
                          
                          const SizedBox(height: 24),
                          
                          // Прогресс бар
                          LinearProgressIndicator(
                            value: _correctAnswers / widget.tasks.length,
                            backgroundColor: Colors.grey[300],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _correctAnswers == widget.tasks.length
                                  ? Colors.green
                                  : _correctAnswers >= widget.tasks.length * 0.7
                                      ? Colors.orange
                                      : Colors.red,
                            ),
                            minHeight: 10,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          
                          const SizedBox(height: 8),
                          
                          Text(
                            '${(_correctAnswers / widget.tasks.length * 100).toStringAsFixed(1)}%',
                            style: TextStyle(
                              fontFamily: 'Klyakson',
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                          
                          const SizedBox(height: 24),
                          
                          // Дополнительная информация
                          if (_correctAnswers == widget.tasks.length) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.green[50],
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.green),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.emoji_events, color: Colors.green[800]),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Отличный результат! Все ответы правильные!',
                                      style: TextStyle(
                                        fontFamily: 'Klyakson',
                                        fontSize: 16,
                                        color: Colors.green[800],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ] else if (_correctAnswers >= widget.tasks.length * 0.7) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.orange[50],
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.orange),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.thumb_up, color: Colors.orange[800]),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Хороший результат! Продолжайте тренироваться!',
                                      style: TextStyle(
                                        fontFamily: 'Klyakson',
                                        fontSize: 16,
                                        color: Colors.orange[800],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ] else ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.red[50],
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.red),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.school, color: Colors.red[800]),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Вам нужно повторить материал и попробовать снова',
                                      style: TextStyle(
                                        fontFamily: 'Klyakson',
                                        fontSize: 16,
                                        color: Colors.red[800],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          
                          const SizedBox(height: 8),
                          
                          if (widget.isRandom)
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.blue[50],
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.blue),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.info_outline, color: Colors.blue[800]),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Результат случайного теста не сохраняется в статистику',
                                      style: TextStyle(
                                        fontFamily: 'Klyakson',
                                        fontSize: 16,
                                        color: Colors.blue[800],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          
                          const SizedBox(height: 32),
                          
                          // Кнопка закрытия
                          Container(
                            height: 60,
                            width: double.infinity,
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
                                Navigator.of(context).pop();
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: const Color.fromARGB(255, 31, 30, 38),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  'Понятно',
                                  style: const TextStyle(
                                    fontSize: 20,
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
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _resetTest() {
    for (var controller in _controllers) {
      controller.clear();
    }
    setState(() {
      _isCorrect = List.filled(widget.tasks.length, false);
      _testCompleted = false;
      _correctAnswers = 0;
    });
    // Прокрутка в начало при сбросе теста
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Тест по ${widget.subject}',
          style: const TextStyle(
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
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: AppTheme.paperBackground,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              // Пространство под AppBar
              SizedBox(height: kToolbarHeight + MediaQuery.of(context).padding.top),
              
              // Основной контент с вопросами
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: ListView.builder(
                    controller: _scrollController,
                    itemCount: widget.tasks.length + 1, // +1 для кнопки
                    itemBuilder: (context, index) {
                      // Если это последний элемент - показываем кнопку
                      if (index == widget.tasks.length) {
                        return Container(
                          height: 60,
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: const BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage('assets/images/handwritten_button.png'),
                              fit: BoxFit.fill,
                            ),
                          ),
                          child: TextButton(
                            onPressed: () {
                              SoundManager.playPenClick();
                              _testCompleted ? _resetTest() : _checkAnswers();
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: const Color.fromARGB(255, 31, 30, 38),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: Center(
                              child: Text(
                                _testCompleted 
                                  ? 'Пройти тест заново'
                                  : 'Проверить ответы',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Klyakson',
                                ),
                              ),
                            ),
                          ),
                        );
                      }
                      
                      // Иначе показываем вопрос
                      final task = widget.tasks[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        color: _testCompleted
                            ? (_isCorrect[index] 
                                ? Colors.green[50] 
                                : Colors.red[50])
                            : Colors.white.withOpacity(0.9),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(
                            color: Color.fromARGB(255, 31, 30, 38),
                            width: 1.5,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Задание ${index + 1}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                      fontFamily: 'Klyakson',
                                      color: Color.fromARGB(255, 31, 30, 38),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              
                              if (task.imagePath != null && task.imagePath!.isNotEmpty) ...[
                                Center(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: const Color.fromARGB(255, 31, 30, 38),
                                        width: 1,
                                      ),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.asset(
                                        task.imagePath!,
                                        width: double.infinity,
                                        height: 180,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          return Container(
                                            height: 180,
                                            color: Colors.grey[200],
                                            child: const Center(
                                              child: Icon(
                                                Icons.image_not_supported,
                                                color: Colors.grey,
                                                size: 50,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                              
                              Text(
                                task.question,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontFamily: 'Klyakson',
                                ),
                                textAlign: TextAlign.left,
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _controllers[index],
                                decoration: InputDecoration(
                                  labelText: 'Ваш ответ',
                                  labelStyle: const TextStyle(
                                    fontFamily: 'Klyakson',
                                    color: Color.fromARGB(255, 31, 30, 38),
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(
                                      color: Color.fromARGB(255, 31, 30, 38),
                                    ),
                                  ),
                                  suffixIcon: _testCompleted
                                      ? Icon(
                                          _isCorrect[index]
                                              ? Icons.check
                                              : Icons.close,
                                          color: _isCorrect[index]
                                              ? Colors.green
                                              : Colors.red,
                                        )
                                      : null,
                                ),
                                readOnly: _testCompleted,
                                style: const TextStyle(fontFamily: 'Klyakson'),
                              ),
                              if (_testCompleted && !_isCorrect[index])
                                Padding(
                                  padding: const EdgeInsets.only(top: 8.0),
                                  child: Text(
                                    'Правильный ответ: ${task.answer}',
                                    style: TextStyle(
                                      color: Colors.grey[700],
                                      fontStyle: FontStyle.italic,
                                      fontFamily: 'Klyakson',
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}