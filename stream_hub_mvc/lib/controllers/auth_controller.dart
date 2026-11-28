import 'package:flutter/material.dart';
import '../models/user_model.dart';

class AuthController extends ChangeNotifier {
  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  // Usuarios predefinidos (con contraseña "1234" para pruebas formales)
  final List<UserModel> demoUsers = [
    UserModel(
      id: '1',
      name: 'DJ Admin',
      email: 'root@streamhub.com',
      role: UserRole.root,
    ),
    UserModel(
      id: '2',
      name: 'Elena Vance',
      email: 'critica@dailybugle.com',
      role: UserRole.critic,
      mediaOutlet: 'Daily Cinema Press',
    ),
    UserModel(
      id: '3',
      name: 'Usuario Invitado',
      email: 'fan@streamhub.com',
      role: UserRole.user,
    ),
  ];

  final Map<String, String> _passwords = {
    'root@streamhub.com': '1234',
    'critica@dailybugle.com': '1234',
    'fan@streamhub.com': '1234',
  };

  String? loginWithCredentials(String email, String password) {
    final cleanEmail = email.trim().toLowerCase();
    final userIndex = demoUsers.indexWhere((u) => u.email.toLowerCase() == cleanEmail);

    if (userIndex == -1) {
      return 'No existe una cuenta registrada con ese correo.';
    }
    if (_passwords[cleanEmail] != password) {
      return 'Contraseña incorrecta (usa 1234 para cuentas demo).';
    }

    _currentUser = demoUsers[userIndex];
    notifyListeners();
    return null;
  }

  String? registerUser(String name, String email, String password) {
    final cleanEmail = email.trim().toLowerCase();
    if (name.trim().isEmpty || cleanEmail.isEmpty || password.isEmpty) {
      return 'Completa todos los campos.';
    }
    if (demoUsers.any((u) => u.email.toLowerCase() == cleanEmail)) {
      return 'Ese correo ya está registrado.';
    }

    final newUser = UserModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name.trim(),
      email: cleanEmail,
      role: UserRole.user,
    );

    demoUsers.add(newUser);
    _passwords[cleanEmail] = password;
    _currentUser = newUser;
    notifyListeners();
    return null;
  }

  void loginWithUser(UserModel user) {
    _currentUser = user;
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}