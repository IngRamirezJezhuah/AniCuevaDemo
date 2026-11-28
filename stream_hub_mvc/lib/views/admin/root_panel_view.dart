import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/api_constants.dart';
import '../../core/constants/app_colors.dart';
import '../../controllers/catalog_controller.dart';
import '../../models/media_item_model.dart';

class RootPanelView extends StatefulWidget {
  const RootPanelView({super.key});

  @override
  State<RootPanelView> createState() => _RootPanelViewState();
}

class _RootPanelViewState extends State<RootPanelView> {
  final _searchCtrl = TextEditingController();
  List<MediaItemModel> _searchResults = [];
  bool _searching = false;

  Future<void> _runSearch(CatalogController ctrl) async {
    if (_searchCtrl.text.trim().isEmpty) return;
    setState(() => _searching = true);
    final res = await ctrl.searchTmdbForAdmin(_searchCtrl.text.trim());
    setState(() {
      _searchResults = res;
      _searching = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final catalogCtrl = context.watch<CatalogController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Panel Root - Gestión de Cartelera')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Columna Izquierda: Buscar en TMDB para agregar
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('1. Buscar en API TMDB', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchCtrl,
                          onSubmitted: (_) => _runSearch(catalogCtrl),
                          decoration: const InputDecoration(
                            hintText: 'Ej. Oppenheimer, Demon Slayer, Dune...',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.crunchyOrange,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                        ),
                        onPressed: () => _runSearch(catalogCtrl),
                        child: const Text('Buscar', style: TextStyle(color: Colors.black)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_searching)
                    const Center(child: CircularProgressIndicator())
                  else
                    Expanded(
                      child: ListView.builder(
                        itemCount: _searchResults.length,
                        itemBuilder: (context, index) {
                          final item = _searchResults[index];
                          final alreadyAdded = catalogCtrl.fullCatalog.any((e) => e.id == item.id);
                          return ListTile(
                            leading: item.posterPath.isNotEmpty
                                ? Image.network('${ApiConstants.imageBaseUrl}${item.posterPath}', width: 40)
                                : const Icon(Icons.movie),
                            title: Text(item.title),
                            subtitle: Text('${item.mediaType.toUpperCase()} • ⭐ ${item.voteAverage}'),
                            trailing: ElevatedButton(
                              onPressed: alreadyAdded
                                  ? null
                                  : () => catalogCtrl.addOrUpdateMediaInCatalog(item),
                              child: Text(alreadyAdded ? 'En cartelera' : '+ Agregar'),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),

            const VerticalDivider(width: 40, color: Colors.white12),

            // Columna Derecha: Cartelera Activa
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('2. Cartelera Activa (${catalogCtrl.fullCatalog.length})',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.builder(
                      itemCount: catalogCtrl.fullCatalog.length,
                      itemBuilder: (context, index) {
                        final item = catalogCtrl.fullCatalog[index];
                        return Card(
                          child: ListTile(
                            title: Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                            subtitle: Text(item.isFeatured ? 'En Carrusel Principal' : 'Catálogo estándar'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Destacar en Carrusel',
                                  icon: Icon(
                                    item.isFeatured ? Icons.star : Icons.star_border,
                                    color: AppColors.crunchyOrange,
                                  ),
                                  onPressed: () => catalogCtrl.toggleFeatured(item.id),
                                ),
                                IconButton(
                                  tooltip: 'Quitar de cartelera',
                                  icon: const Icon(Icons.delete, color: AppColors.netflixRed),
                                  onPressed: () => catalogCtrl.removeMediaFromCatalog(item.id),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}