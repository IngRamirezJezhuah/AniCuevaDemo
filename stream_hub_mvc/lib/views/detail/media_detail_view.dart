import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/api_constants.dart';
import '../../core/constants/app_colors.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/catalog_controller.dart';
import '../../controllers/review_controller.dart';
import '../../models/media_item_model.dart';
import '../../models/review_model.dart';
import '../../models/user_model.dart';
import '../../services/tmdb_service.dart';

class MediaDetailView extends StatefulWidget {
  final MediaItemModel item;
  const MediaDetailView({super.key, required this.item});

  @override
  State<MediaDetailView> createState() => _MediaDetailViewState();
}

class _MediaDetailViewState extends State<MediaDetailView> {
  final _headlineCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  double _rating = 4.5;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CatalogController>().ensureRuntimeLoaded(widget.item);
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().currentUser!;
    final catalogCtrl = context.watch<CatalogController>();
    final reviewCtrl = context.watch<ReviewController>();
    final reviews = reviewCtrl.getReviewsForMedia(widget.item.id);
    final isFav = catalogCtrl.favoriteIds.contains(widget.item.id);

    final genres = widget.item.genreIds
        .map((id) => TmdbService.genreMap[id])
        .whereType<String>()
        .join(', ');

    return Scaffold(
      appBar: AppBar(title: Text(widget.item.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1050),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Cabecera con Póster e Info
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        '${ApiConstants.imageBaseUrl}${widget.item.posterPath}',
                        width: 240,
                        height: 360,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 32),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.item.title,
                            style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 16,
                            children: [
                              Text('⭐ ${widget.item.voteAverage.toStringAsFixed(1)} TMDB',
                                  style: const TextStyle(color: AppColors.crunchyOrange, fontWeight: FontWeight.bold)),
                              Text('⏱ ${widget.item.runtimeFormatted}',
                                  style: const TextStyle(color: AppColors.textSecondary)),
                              Text('📅 ${widget.item.releaseDate}',
                                  style: const TextStyle(color: AppColors.textSecondary)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text('Géneros: ${genres.isEmpty ? "General" : genres}',
                              style: const TextStyle(color: AppColors.crunchyOrange)),
                          const SizedBox(height: 18),
                          Text(
                            widget.item.overview,
                            style: const TextStyle(fontSize: 16, height: 1.5, color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.netflixRed,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                                ),
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Reproduciendo "${widget.item.title}"...')),
                                  );
                                },
                                icon: const Icon(Icons.play_arrow),
                                label: const Text('Reproducir ahora'),
                              ),
                              const SizedBox(width: 14),
                              OutlinedButton.icon(
                                onPressed: () => catalogCtrl.toggleFavorite(widget.item.id),
                                icon: Icon(isFav ? Icons.favorite : Icons.favorite_border,
                                    color: isFav ? AppColors.netflixRed : Colors.white),
                                label: Text(isFav ? 'En Para ti' : 'Agregar a Para ti'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const Divider(height: 56, color: Colors.white12),

                // Formulario exclusivo para CRÍTICO / NEWSPAPER
                if (user.role == UserRole.critic) ...[
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.crunchyOrange.withValues(alpha: 0.5)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Publicar Crítica Oficial (${user.mediaOutlet ?? "Prensa"})',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.crunchyOrange),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _headlineCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Titular de la reseña',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _contentCtrl,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Análisis y opinión',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Text('Puntuación: ${_rating.toStringAsFixed(1)} / 5.0'),
                            Expanded(
                              child: Slider(
                                value: _rating,
                                min: 1,
                                max: 5,
                                divisions: 8,
                                activeColor: AppColors.crunchyOrange,
                                onChanged: (val) => setState(() => _rating = val),
                              ),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: AppColors.crunchyOrange),
                              onPressed: () {
                                if (_headlineCtrl.text.isEmpty || _contentCtrl.text.isEmpty) return;
                                reviewCtrl.addReview(
                                  ReviewModel(
                                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                                    mediaId: widget.item.id,
                                    authorName: user.name,
                                    mediaOutlet: user.mediaOutlet ?? 'Prensa Independiente',
                                    headline: _headlineCtrl.text,
                                    content: _contentCtrl.text,
                                    rating: _rating,
                                    createdAt: DateTime.now(),
                                  ),
                                );
                                _headlineCtrl.clear();
                                _contentCtrl.clear();
                              },
                              child: const Text('Publicar Reseña', style: TextStyle(color: Colors.black)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                ],

                // Listado de Reseñas
                const Text('Reseñas de la Prensa y Críticos',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                if (reviews.isEmpty)
                  const Text('Aún no hay críticas publicadas para este título.',
                      style: TextStyle(color: AppColors.textSecondary))
                else
                  ...reviews.map((r) => Card(
                        margin: const EdgeInsets.only(bottom: 14),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Chip(
                                    label: Text(r.mediaOutlet, style: const TextStyle(fontSize: 11)),
                                    backgroundColor: AppColors.crunchyOrange.withValues(alpha: 0.2),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(r.authorName, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  const Spacer(),
                                  Text('⭐ ${r.rating.toStringAsFixed(1)} / 5.0',
                                      style: const TextStyle(
                                          color: AppColors.crunchyOrange, fontWeight: FontWeight.bold)),
                                  if (user.role == UserRole.root)
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: AppColors.netflixRed, size: 18),
                                      onPressed: () => reviewCtrl.deleteReview(r.id),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text('"${r.headline}"',
                                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 6),
                              Text(r.content, style: const TextStyle(color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                      )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}