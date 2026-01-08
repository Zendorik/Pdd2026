import 'package:flutter/material.dart';
import 'package:app/app_theme.dart';
import 'package:app/sound_manager.dart';
import 'general_provisions_screen.dart';  // п1. Общие положения
import 'driver_duties_screen.dart';       // п2. Общие обязанности водителя
import 'traffic_signals_screen.dart';     // п6. Сигналы светофора и регулировщика
import 'statistics_screen.dart';

class SubjectSelectionScreen extends StatelessWidget {
  const SubjectSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Выберите тему ПДД',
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
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            color: const Color.fromARGB(255, 31, 30, 38),
            onPressed: () {
              SoundManager.playPenClick();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const StatisticsScreen(),
                ),
              );
            },
            tooltip: 'Статистика',
          ),
        ],
      ),
      body: Container(
        decoration: AppTheme.paperBackground,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildTopicButton(
                      title: 'Общие положения',
                      icon: Icons.description,  // Иконка для правил/положений
                      onPressed: () => _navigateTo(context, const GeneralProvisionsScreen()),
                    ),
                    const SizedBox(height: 20),
                    _buildTopicButton(
                      title: 'Общие обязанности водителя',
                      icon: Icons.drive_eta,  // Иконка автомобиля/водителя
                      onPressed: () => _navigateTo(context, const DriverDutiesScreen()),
                    ),
                    const SizedBox(height: 20),
                    _buildTopicButton(
                      title: 'Сигналы светофора и регулировщика',
                      icon: Icons.traffic,  // Иконка светофора
                      onPressed: () => _navigateTo(context, const TrafficSignalsScreen()),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _navigateTo(BuildContext context, Widget screen) {
    SoundManager.playPenClick();
    Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
  }


Widget _buildTopicButton({
  required String title,
  required IconData icon,
  required VoidCallback onPressed,
}) {
  return Container(
    width: double.infinity, // Широкая кнопка на всю ширину
    margin: const EdgeInsets.symmetric(horizontal: 0), // Убраны боковые отступы
    height: 85,
    decoration: BoxDecoration(
      image: const DecorationImage(
        image: AssetImage('assets/images/handwritten_button.png'),
        fit: BoxFit.fill,
      ),
      borderRadius: BorderRadius.circular(12), // Закругленные углы
    ),
    child: TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: const Color.fromARGB(255, 31, 30, 38),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 32), // Увеличенная иконка
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 20, // Увеличенный размер шрифта
                fontWeight: FontWeight.w600,
                fontFamily: 'Klyakson',
              ),
              textAlign: TextAlign.left,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.arrow_forward_ios, size: 20, color: Color.fromARGB(255, 31, 30, 38)), // Стрелка вправо
        ],
      ),
    ),
  );
}
}