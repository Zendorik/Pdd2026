import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:app/data/models/user.dart';
import 'package:app/data/repositories/user_repository.dart';
import 'package:app/data/repositories/progress_repository.dart';
import 'package:app/data/models/test_progress.dart';
import 'package:uuid/uuid.dart';
import 'package:app/services/auth_result.dart'; 

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final UserRepository _userRepository = UserRepository();
  final ProgressRepository _progressRepository = ProgressRepository();
  User? _currentUser;

  /// Получить текущего авторизованного пользователя
  User? get currentUser => _currentUser;

  /// Проверить, авторизован ли пользователь
  bool get isAuthenticated => _currentUser != null;

  /// Хеширование пароля с использованием SHA-256
  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Инициализация тестов для нового пользователя
  Future<void> _initializeUserTests(String userId) async {
    try {
      final now = DateTime.now();
      
      // Создаем начальные записи для всех тестов с правильным количеством вопросов
      final initialTests = [
        // Общие положения (7 вопросов в каждом варианте)
        TestProgress(
          id: '1', // Вариант 1
          userId: userId,
          subjectId: 'general_provisions',
          correctAnswers: 0,
          totalQuestions: 7,
          updatedAt: now,
        ),
        TestProgress(
          id: '2', // Вариант 2
          userId: userId,
          subjectId: 'general_provisions',
          correctAnswers: 0,
          totalQuestions: 7,
          updatedAt: now,
        ),
        
        // Общие обязанности водителя (7 вопросов в каждом варианте)
        TestProgress(
          id: '1',
          userId: userId,
          subjectId: 'driver_duties',
          correctAnswers: 0,
          totalQuestions: 7,
          updatedAt: now,
        ),
        TestProgress(
          id: '2',
          userId: userId,
          subjectId: 'driver_duties',
          correctAnswers: 0,
          totalQuestions: 7,
          updatedAt: now,
        ),
        
        // Сигналы светофора и регулировщика (вариант 1: 8 вопросов, вариант 2: 7 вопросов)
        TestProgress(
          id: '1',
          userId: userId,
          subjectId: 'traffic_signals',
          correctAnswers: 0,
          totalQuestions: 8, // Вариант 1: 8 вопросов
          updatedAt: now,
        ),
        TestProgress(
          id: '2',
          userId: userId,
          subjectId: 'traffic_signals',
          correctAnswers: 0,
          totalQuestions: 7, // Вариант 2: 7 вопросов
          updatedAt: now,
        ),
      ];

      // Сохраняем все тесты
      for (final test in initialTests) {
        await _progressRepository.saveProgress(test);
      }
      
      print('✅ Инициализированы тесты для нового пользователя $userId');
    } catch (e) {
      print('❌ Ошибка инициализации тестов: $e');
    }
  }

  /// Проверить и инициализировать тесты для существующего пользователя
  Future<void> _checkAndInitializeTests(String userId) async {
    try {
      // Получаем все тесты пользователя
      final userTests = _progressRepository.getAllProgressForUser(userId);
      
      // Проверяем, есть ли тесты
      if (userTests.isEmpty) {
        // Если тестов нет - инициализируем
        await _initializeUserTests(userId);
        print('✅ Инициализированы тесты для существующего пользователя $userId');
      } else {
        // Проверяем наличие всех необходимых тестов
        final testConfig = {
          'general_provisions': {'1': 7, '2': 7},
          'driver_duties': {'1': 7, '2': 7},
          'traffic_signals': {'1': 8, '2': 7}, // Вариант 1: 8 вопросов, вариант 2: 7 вопросов
        };
        
        bool needsInitialization = false;
        
        for (final entry in testConfig.entries) {
          final subject = entry.key;
          final variants = entry.value;
          
          for (final variantEntry in variants.entries) {
            final variant = variantEntry.key;
            final questionsCount = variantEntry.value;
            
            // Проверяем, есть ли тест с таким ID
            bool testExists = false;
            for (final test in userTests) {
              if (test.subjectId == subject && test.id == variant) {
                testExists = true;
                // Проверяем, правильно ли установлено количество вопросов
                if (test.totalQuestions != questionsCount) {
                  // Обновляем количество вопросов если не совпадает
                  final updatedTest = TestProgress(
                    id: test.id,
                    userId: test.userId,
                    subjectId: test.subjectId,
                    correctAnswers: test.correctAnswers,
                    totalQuestions: questionsCount,
                    updatedAt: DateTime.now(),
                  );
                  await _progressRepository.saveProgress(updatedTest);
                  print('📝 Обновлено количество вопросов для $subject вариант $variant');
                }
                break;
              }
            }
            
            if (!testExists) {
              // Создаем недостающий тест
              final newTest = TestProgress(
                id: variant,
                userId: userId,
                subjectId: subject,
                correctAnswers: 0,
                totalQuestions: questionsCount,
                updatedAt: DateTime.now(),
              );
              await _progressRepository.saveProgress(newTest);
              needsInitialization = true;
              print('➕ Добавлен тест: $subject вариант $variant ($questionsCount вопросов)');
            }
          }
        }
        
        if (needsInitialization) {
          print('✅ Дополнительные тесты инициализированы для пользователя $userId');
        }
      }
    } catch (e) {
      print('❌ Ошибка проверки тестов: $e');
    }
  }

  /// Регистрация нового пользователя
  Future<AuthResult> register(
    String email,
    String password, {
    String? name,
  }) async {
    try {
      // Проверяем, не существует ли уже пользователь с таким email
      if (_userRepository.emailExists(email)) {
        return AuthResult(
          success: false,
          message: 'Пользователь с таким email уже зарегистрирован',
        );
      }

      // Создаем нового пользователя
      final user = User(
        id: const Uuid().v4(),
        email: email.toLowerCase().trim(),
        hashedPassword: _hashPassword(password),
        createdAt: DateTime.now(),
        name: name,
        avatarId: User.defaultAvatarId,
      );

      // Сохраняем в базу данных
      await _userRepository.save(user);

      // ИНИЦИАЛИЗИРУЕМ ТЕСТЫ ДЛЯ НОВОГО ПОЛЬЗОВАТЕЛЯ
      await _initializeUserTests(user.id);

      // Автоматически входим после регистрации
      _currentUser = user;

      return AuthResult(
        success: true,
        message: 'Регистрация успешна',
        user: user,
      );
    } catch (e) {
      print('❌ Ошибка регистрации: $e');
      return AuthResult(
        success: false,
        message: 'Ошибка регистрации: $e',
      );
    }
  }

  /// Вход пользователя
  Future<AuthResult> login(String email, String password) async {
    try {
      final user = _userRepository.findByEmail(email);
      
      if (user == null) {
        return AuthResult(
          success: false,
          message: 'Пользователь с таким email не найден',
        );
      }

      // Проверяем пароль
      final hashedPassword = _hashPassword(password);
      if (user.hashedPassword != hashedPassword) {
        return AuthResult(
          success: false,
          message: 'Неверный пароль',
        );
      }

      // Сохраняем пользователя обратно (для миграции данных)
      await _userRepository.save(user);

      // ПРОВЕРЯЕМ И ИНИЦИАЛИЗИРУЕМ ТЕСТЫ ПРИ ВХОДЕ
      await _checkAndInitializeTests(user.id);

      // Входим
      _currentUser = user;

      return AuthResult(
        success: true,
        message: 'Вход выполнен успешно',
        user: user,
      );
    } catch (e) {
      print('❌ Ошибка входа: $e');
      return AuthResult(
        success: false,
        message: 'Ошибка входа: $e',
      );
    }
  }

  /// Выход пользователя
  void logout() {
    _currentUser = null;
  }
}