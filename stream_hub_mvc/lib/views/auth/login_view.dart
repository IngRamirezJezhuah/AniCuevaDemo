import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../controllers/auth_controller.dart';
import '../../models/user_model.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _isRegisterMode = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  void _submit(AuthController authCtrl) {
    setState(() => _errorMessage = null);

    final error = _isRegisterMode
        ? authCtrl.registerUser(_nameCtrl.text, _emailCtrl.text, _passwordCtrl.text)
        : authCtrl.loginWithCredentials(_emailCtrl.text, _passwordCtrl.text);

    if (error != null) {
      setState(() => _errorMessage = error);
    }
  }

  void _openTestProfilesModal(BuildContext context, AuthController authCtrl) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: 420,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Perfiles de Prueba (Roles)',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const Text(
                'Acceso rápido para demostrar permisos en presentación (Pass: 1234):',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 16),
              ...authCtrl.demoUsers.map((user) => _RoleTile(
                    user: user,
                    onTap: () {
                      Navigator.pop(ctx);
                      authCtrl.loginWithUser(user);
                    },
                  )),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authCtrl = context.read<AuthController>();

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Imagen de fondo cinematográfica (Blade Runner / Sci-Fi backdrop de TMDB)
          Image.network(
            'https://image.tmdb.org/t/p/original/ilRyazdMJwN05exqhwK4tMKBYZs.jpg',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(color: AppColors.background),
          ),

          // Degradado oscuro de izquierda a derecha para legibilidad
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Colors.black.withValues(alpha: 0.45),
                  AppColors.background.withValues(alpha: 0.88),
                  AppColors.background,
                ],
                stops: const [0.0, 0.55, 0.85],
              ),
            ),
          ),

          // Contenido principal: Branding a la izquierda + Formulario a la derecha
          Row(
            children: [
              // Columna Izquierda (Hero visual)
              Expanded(
                flex: 6,
                child: Padding(
                  padding: const EdgeInsets.all(64),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.play_circle_fill, color: AppColors.netflixRed, size: 36),
                          const SizedBox(width: 10),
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
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Películas, series y críticas\nen un solo lugar.',
                            style: TextStyle(fontSize: 42, fontWeight: FontWeight.w900, height: 1.15),
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Explora la cartelera curada, descubre el Top 10 del momento\ny lee reseñas verificadas de la prensa.',
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 16, height: 1.4),
                          ),
                        ],
                      ),
                      const SizedBox.shrink(),
                    ],
                  ),
                ),
              ),

              // Columna Derecha (Cuadro de Login tradicional)
              Expanded(
                flex: 4,
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Container(
                      width: 400,
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: AppColors.surface.withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white12),
                        boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 30)],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            _isRegisterMode ? 'Crear cuenta' : 'Iniciar sesión',
                            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _isRegisterMode
                                ? 'Regístrate como suscriptor para guardar tus favoritos'
                                : 'Ingresa tus credenciales para continuar',
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                          ),
                          const SizedBox(height: 24),

                          if (_isRegisterMode) ...[
                            TextField(
                              controller: _nameCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Nombre completo',
                                prefixIcon: Icon(Icons.person_outline),
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],

                          TextField(
                            controller: _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                            onSubmitted: (_) => _submit(authCtrl),
                            decoration: const InputDecoration(
                              labelText: 'Correo electrónico',
                              hintText: 'usuario@streamhub.com',
                              prefixIcon: Icon(Icons.email_outlined),
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 16),

                          TextField(
                            controller: _passwordCtrl,
                            obscureText: _obscurePassword,
                            onSubmitted: (_) => _submit(authCtrl),
                            decoration: InputDecoration(
                              labelText: 'Contraseña',
                              prefixIcon: const Icon(Icons.lock_outline),
                              border: const OutlineInputBorder(),
                              suffixIcon: IconButton(
                                icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                              ),
                            ),
                          ),

                          if (_errorMessage != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              _errorMessage!,
                              style: const TextStyle(color: AppColors.netflixRed, fontSize: 12),
                            ),
                          ],

                          const SizedBox(height: 22),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.netflixRed,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            onPressed: () => _submit(authCtrl),
                            child: Text(
                              _isRegisterMode ? 'Registrarme y entrar' : 'Entrar',
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                            ),
                          ),

                          const SizedBox(height: 14),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _isRegisterMode = !_isRegisterMode;
                                _errorMessage = null;
                              });
                            },
                            child: Text(
                              _isRegisterMode
                                  ? '¿Ya tienes cuenta? Inicia sesión'
                                  : '¿Nuevo en StreamHub? Regístrate aquí',
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                            ),
                          ),

                          const Divider(height: 28, color: Colors.white12),

                          // Botón discreto para abrir el selector de roles de prueba
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.crunchyOrange,
                              side: BorderSide(color: AppColors.crunchyOrange.withValues(alpha: 0.4)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            onPressed: () => _openTestProfilesModal(context, authCtrl),
                            icon: const Icon(Icons.developer_mode, size: 18),
                            label: const Text('Perfiles de prueba (Roles)', style: TextStyle(fontSize: 12)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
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
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surfaceHover,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _badgeColor.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: _badgeColor.withValues(alpha: 0.2),
                child: Icon(_roleIcon, color: _badgeColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    Text(
                      user.email,
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _badgeColor,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  user.roleLabel,
                  style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}