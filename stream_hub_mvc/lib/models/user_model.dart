enum UserRole { root, critic, user }

class UserModel {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String? mediaOutlet; // Solo para críticos (ej. "CinePremiere", "El Siglo")

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.mediaOutlet,
  });

  String get roleLabel {
    switch (role) {
      case UserRole.root:
        return 'ROOT ADMIN';
      case UserRole.critic:
        return 'CRÍTICO / PRENSA';
      case UserRole.user:
        return 'SUSCRIPTOR';
    }
  }
}