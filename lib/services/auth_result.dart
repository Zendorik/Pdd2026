import 'package:app/data/models/user.dart';

/// Результат операции аутентификации
class AuthResult {
  final bool success;
  final String message;
  final User? user;

  AuthResult({
    required this.success,
    required this.message,
    this.user,
  });
}