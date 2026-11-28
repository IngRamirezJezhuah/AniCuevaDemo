import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../controllers/auth_controller.dart';
import '../../../controllers/catalog_controller.dart';
import '../../../models/user_model.dart';
import '../../../services/tmdb_service.dart';
import '../../admin/root_panel_view.dart';

class WebNavbar extends StatelessWidget {
  const WebNavbar({super.key});

  @override
  Widget build(BuildContext context) {
    final authCtrl = context.watch<AuthController>();
    final catalogCtrl = context.watch<CatalogController>();
    final user = authCtrl.currentUser!;

    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: Colors.white10)),
      ),
      child: Row(
        children: [
          // Logo
          InkWell(
            onTap: () => catalogCtrl.setTab('inicio'),
            child: RichText(
              text: const TextSpan(
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                children: [
                  TextSpan(text: 'STREAM', style: TextStyle(color: AppColors.netflixRed)),
                  TextSpan(text: 'HUB', style: TextStyle(color: AppColors.crunchyOrange)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 36),

          // Enlaces de navegación
          _NavItem(
            label: 'Inicio',
            isActive: catalogCtrl.activeTab == 'inicio' && catalogCtrl.selectedGenreId == null,
            onTap: () => catalogCtrl.setTab('inicio'),
          ),
          _NavItem(
            label: 'Películas',
            isActive: catalogCtrl.activeTab == 'movie',
            onTap: () => catalogCtrl.setTab('movie'),
          ),
          _NavItem(
            label: 'Series',
            isActive: catalogCtrl.activeTab == 'tv',
            onTap: () => catalogCtrl.setTab('tv'),
          ),

          // Menú desplegable de Género
          PopupMenuButton<int?>(
            tooltip: 'Filtrar por género',
            color: AppColors.surfaceHover,
            onSelected: (genreId) {
              catalogCtrl.setTab('genero');
              catalogCtrl.setGenre(genreId);
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: null, child: Text('Todos los géneros')),
              ...TmdbService.genreMap.entries.map(
                (e) => PopupMenuItem(value: e.key, child: Text(e.value)),
              ),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  Text(
                    catalogCtrl.selectedGenreId != null
                        ? TmdbService.genreMap[catalogCtrl.selectedGenreId] ?? 'Género'
                        : 'Género',
                    style: TextStyle(
                      color: catalogCtrl.selectedGenreId != null
                          ? AppColors.crunchyOrange
                          : AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Icon(Icons.arrow_drop_down, color: AppColors.textSecondary),
                ],
              ),
            ),
          ),

          _NavItem(
            label: 'Para ti',
            isActive: catalogCtrl.activeTab == 'parati',
            onTap: () => catalogCtrl.setTab('parati'),
          ),

          const Spacer(),

          // Botón exclusivo ROOT
          if (user.role == UserRole.root)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.netflixRed,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RootPanelView()),
                  );
                },
                icon: const Icon(Icons.tune, size: 18),
                label: const Text('Panel Root'),
              ),
            ),

          // Indicador de Rol + Logout
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white10,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Text(
                  '${user.name} (${user.roleLabel})',
                  style: const TextStyle(fontSize: 12, color: AppColors.crunchyOrange, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Cambiar de perfil / Salir',
                  icon: const Icon(Icons.logout, size: 18, color: Colors.white70),
                  onPressed: () => authCtrl.logout(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({required this.label, required this.isActive, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : AppColors.textSecondary,
            fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}