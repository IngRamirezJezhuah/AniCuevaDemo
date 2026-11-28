import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../controllers/auth_controller.dart';
import '../../models/user_model.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final authCtrl = context.read<AuthController>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topRight,
            radius: 1.5,
            colors: [Color(0xFF261015), AppColors.background],
          ),
        ),
        child: Center(
          child: Container(
            width: 440,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white10),
              boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 24)],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.play_circle_fill, color: AppColors.netflixRed, size: 36),
                    const SizedBox(width: 8),
                    RichText(
                      text: const TextSpan(
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                        children: [
                          TextSpan(text: 'STREAM', style: TextStyle(color: AppColors.netflixRed)),
                          TextSpan(text: 'HUB', style: TextStyle(color: AppColors.crunchyOrange)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Selecciona un perfil para iniciar sesión',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                ),
                const SizedBox(height: 28),
                ...authCtrl.demoUsers.map((user) => _RoleTile(
                      user: user,
                      onTap: () => authCtrl.loginWithUser(user),
                    )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleTile extends StatelessWidget {
  final UserModel user;
  final VoidCallback onTap;

  const _RoleTile({required this.user, required this.onTap});

  Color get _badgeColor {
    switch (user.role) {
      case UserRole.root:
        return AppColors.netflixRed;
      case UserRole.critic:
        return AppColors.crunchyOrange;
      case UserRole.user:
        return Colors.blueAccent;
    }
  }

  IconData get _roleIcon {
    switch (user.role) {
      case UserRole.root:
        return Icons.admin_panel_settings;
      case UserRole.critic:
        return Icons.newspaper;
      case UserRole.user:
        return Icons.person;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceHover,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _badgeColor.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: _badgeColor.withValues(alpha: 0.2),
                child: Icon(_roleIcon, color: _badgeColor),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(
                      user.mediaOutlet ?? user.email,
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _badgeColor,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  user.roleLabel,
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}