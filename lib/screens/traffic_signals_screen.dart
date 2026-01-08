import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../sound_manager.dart';
import '../models/pdd_traffic_signals_data.dart';
import 'test_screen.dart';

class TrafficSignalsScreen extends StatefulWidget {
  const TrafficSignalsScreen({super.key});

  @override
  State<TrafficSignalsScreen> createState() => _TrafficSignalsScreenState();
}

class _TrafficSignalsScreenState extends State<TrafficSignalsScreen> {
  int _selectedIndex = 0;
  List<dynamic> _randomTasks = [];

  @override
  void initState() {
    super.initState();
    // Инициализируем случайные тесты при создании
    _updateRandomTasks();
  }

  void _updateRandomTasks() {
    final randomTasks = _getRandomTasks(pddTrafficSignalsTasks, 10);
    setState(() {
      _randomTasks = randomTasks;
    });
  }

  List<dynamic> _getRandomTasks(List<dynamic> allTasks, int count) {
    final shuffled = List.of(allTasks)..shuffle();
    return shuffled.take(count).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'п6. Сигналы светофора и регулировщика',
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
          child: _selectedIndex == 0 
              ? _buildTheoryScreen() 
              : (_selectedIndex == 1 ? _buildPracticeScreen() : _buildTestsScreen()),
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        color: Colors.white.withOpacity(0.8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            // Кнопка Теория
            Expanded(
              child: InkWell(
                onTap: () {
                  SoundManager.playPenClick();
                  _onItemTapped(0);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: _selectedIndex == 0 
                        ? const Color.fromARGB(255, 31, 30, 38).withOpacity(0.1)
                        : Colors.transparent,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.menu_book,
                        color: _selectedIndex == 0
                            ? const Color.fromARGB(255, 31, 30, 38)
                            : const Color.fromARGB(255, 31, 30, 38).withOpacity(0.6),
                        size: 24,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Теория',
                        style: TextStyle(
                          fontSize: 12,
                          fontFamily: 'Klyakson',
                          color: _selectedIndex == 0
                              ? const Color.fromARGB(255, 31, 30, 38)
                              : const Color.fromARGB(255, 31, 30, 38).withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            const SizedBox(width: 8),
            
            // Кнопка Практика
            Expanded(
              child: InkWell(
                onTap: () {
                  SoundManager.playPenClick();
                  _onItemTapped(1);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: _selectedIndex == 1 
                        ? const Color.fromARGB(255, 31, 30, 38).withOpacity(0.1)
                        : Colors.transparent,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.assignment,
                        color: _selectedIndex == 1
                            ? const Color.fromARGB(255, 31, 30, 38)
                            : const Color.fromARGB(255, 31, 30, 38).withOpacity(0.6),
                        size: 24,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Практика',
                        style: TextStyle(
                          fontSize: 12,
                          fontFamily: 'Klyakson',
                          color: _selectedIndex == 1
                              ? const Color.fromARGB(255, 31, 30, 38)
                              : const Color.fromARGB(255, 31, 30, 38).withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            const SizedBox(width: 8),
            
            // Кнопка Тесты
            Expanded(
              child: InkWell(
                onTap: () {
                  SoundManager.playPenClick();
                  _onItemTapped(2);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: _selectedIndex == 2 
                        ? const Color.fromARGB(255, 31, 30, 38).withOpacity(0.1)
                        : Colors.transparent,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.assignment_turned_in,
                        color: _selectedIndex == 2
                            ? const Color.fromARGB(255, 31, 30, 38)
                            : const Color.fromARGB(255, 31, 30, 38).withOpacity(0.6),
                        size: 24,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Тесты',
                        style: TextStyle(
                          fontSize: 12,
                          fontFamily: 'Klyakson',
                          color: _selectedIndex == 2
                              ? const Color.fromARGB(255, 31, 30, 38)
                              : const Color.fromARGB(255, 31, 30, 38).withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  Widget _buildTheoryScreen() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: pddTrafficSignalsTheory.length,
      itemBuilder: (context, index) {
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          color: Colors.white.withOpacity(0.9),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Theme(
            data: Theme.of(context).copyWith(
              dividerColor: Colors.transparent,
            ),
            child: ExpansionTile(
              title: Text(
                pddTrafficSignalsTheory[index].topic,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Klyakson',
                  fontSize: 18,
                  color: Color.fromARGB(255, 31, 30, 38),
                ),
              ),
              onExpansionChanged: (expanded) {
                if (expanded) SoundManager.playPageFlip();
              },
              children: [
                Container(
                  color: Colors.white.withOpacity(0.9),
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    pddTrafficSignalsTheory[index].content,
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPracticeScreen() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: pddTrafficSignalsTasks.length,
      itemBuilder: (context, index) {
        final task = pddTrafficSignalsTasks[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          color: Colors.white.withOpacity(0.9),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Вопрос ${index + 1}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    fontFamily: 'Klyakson',
                    decoration: TextDecoration.underline,
                    color: Color.fromARGB(255, 31, 30, 38),
                  ),
                ),
                const SizedBox(height: 12),
                
                // Картинка по центру (если есть)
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
                
                // Текст вопроса по левому краю
                Text(
                  task.question,
                  style: const TextStyle(
                    fontSize: 16,
                    fontFamily: 'Klyakson',
                  ),
                  textAlign: TextAlign.left,
                ),
                
                const SizedBox(height: 16),
                _buildAnswerButton(context, task.answer, imagePath: task.imagePath),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTestsScreen() {
    final allTasks = pddTrafficSignalsTasks;
    final halfLength = (allTasks.length / 2).ceil();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildVariantCard(
            context,
            'Вариант 1',
            allTasks.sublist(0, halfLength),
            variantNumber: 1,
          ),
          const SizedBox(height: 20),
          _buildVariantCard(
            context,
            'Вариант 2',
            allTasks.sublist(halfLength),
            variantNumber: 2,
          ),
          const SizedBox(height: 20),
          _buildRandomTestCard(context),
          // Добавляем отступ снизу для безопасного отображения над нижней навигацией
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildVariantCard(BuildContext context, String title, List<dynamic> tasks, {required int variantNumber}) {
    return Card(
      elevation: 2,
      color: Colors.white.withOpacity(0.9),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Klyakson',
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color.fromARGB(255, 31, 30, 38),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Количество вопросов: ${tasks.length}',
              style: const TextStyle(
                fontFamily: 'Klyakson',
                fontSize: 16,
                color: Color.fromARGB(255, 31, 30, 38),
              ),
            ),
            const SizedBox(height: 15),
            _buildStartButton(
              context,
              'Начать тест',
              tasks,
              variantNumber: variantNumber,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRandomTestCard(BuildContext context) {
    return Card(
      elevation: 2,
      color: Colors.white.withOpacity(0.9),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.shuffle,
                  color: Color.fromARGB(255, 31, 30, 38),
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Случайный тест',
                  style: const TextStyle(
                    fontFamily: 'Klyakson',
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color.fromARGB(255, 31, 30, 38),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '10 случайных вопросов',
              style: const TextStyle(
                fontFamily: 'Klyakson',
                fontSize: 16,
                color: Color.fromARGB(255, 31, 30, 38),
              ),
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: _buildStartButton(
                    context,
                    'Начать случайный тест',
                    _randomTasks,
                    isRandom: true,
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  onPressed: () {
                    SoundManager.playPenClick();
                    _updateRandomTasks();
                  },
                  icon: const Icon(
                    Icons.refresh,
                    color: Color.fromARGB(255, 31, 30, 38),
                    size: 30,
                  ),
                  tooltip: 'Обновить случайный набор',
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Нажмите ↻ чтобы обновить вопросы',
              style: TextStyle(
                fontFamily: 'Klyakson',
                fontSize: 12,
                color: const Color.fromARGB(255, 31, 30, 38).withOpacity(0.7),
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStartButton(BuildContext context, String text, List<dynamic> tasks, {int? variantNumber, bool isRandom = false}) {
    return Container(
      height: 60,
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
          if (tasks.isNotEmpty) {
            // Определяем ID теста
            String testId;
            if (isRandom) {
              // Для случайного теста генерируем уникальный ID на основе времени
              testId = 'traffic_signals_random_${DateTime.now().millisecondsSinceEpoch}';
            } else if (variantNumber != null) {
              // Для вариантов используем фиксированный ID
              testId = variantNumber.toString(); // "1" для Варианта 1, "2" для Варианта 2
            } else {
              // Запасной вариант (не должен использоваться)
              testId = 'traffic_signals_general';
            }
            
            // Навигация на экран тестирования
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => TestScreen(
                  subject: 'Сигналы светофора и регулировщика',
                  tasks: tasks,
                  isRandom: isRandom,
                  testId: testId, // Передаем ID теста
                ),
              ),
            );
          }
        },
        style: TextButton.styleFrom(
          foregroundColor: const Color.fromARGB(255, 31, 30, 38),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Center(
          child: Text(
            text,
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

  Widget _buildAnswerButton(BuildContext context, String answer, {String? imagePath}) {
    return Container(
      height: 60,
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
          _showAnswerDialog(context, answer, imagePath: imagePath);
        },
        style: TextButton.styleFrom(
          foregroundColor: const Color.fromARGB(255, 31, 30, 38),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: const Center(
          child: Text(
            'Показать ответ',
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

  void _showAnswerDialog(BuildContext context, String answer, {String? imagePath}) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.white.withOpacity(0.95),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Правильный ответ',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Klyakson',
                      color: Color.fromARGB(255, 31, 30, 38),
                    ),
                  ),
                  
                  // Картинка по центру (если есть)
                  if (imagePath != null && imagePath.isNotEmpty) ...[
                    const SizedBox(height: 16),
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
                            imagePath,
                            width: double.infinity,
                            height: 150,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 150,
                                color: Colors.grey[200],
                                child: const Center(
                                  child: Icon(
                                    Icons.image_not_supported,
                                    color: Colors.grey,
                                    size: 40,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  
                  // Текст ответа по левому краю
                  Text(
                    answer,
                    style: const TextStyle(
                      fontSize: 16,
                      fontFamily: 'Klyakson',
                    ),
                    textAlign: TextAlign.left,
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: _buildCloseButton(context),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCloseButton(BuildContext context) {
    return Container(
      height: 55,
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
          Navigator.pop(context);
        },
        style: TextButton.styleFrom(
          foregroundColor: const Color.fromARGB(255, 31, 30, 38),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 28),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: const Text(
          'Закрыть',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'Klyakson',
          ),
        ),
      ),
    );
  }
}