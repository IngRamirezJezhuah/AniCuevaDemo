import 'package:flutter/material.dart';
import '../models/user_model.dart';

class AuthController extends ChangeNotifier {
  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  // Usuarios predefinidos para la simulación de roles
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

  void loginWithUser(UserModel user) {
    _currentUser = user;
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}