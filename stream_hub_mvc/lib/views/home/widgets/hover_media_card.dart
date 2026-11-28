import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_colors.dart';
import '../../../controllers/catalog_controller.dart';
import '../../../models/media_item_model.dart';
import '../../../services/tmdb_service.dart';
import '../../detail/media_detail_view.dart';

class HoverMediaCard extends StatefulWidget {
  final MediaItemModel item;
  final int? rankNumber; // Opcional para el Top 10

  const HoverMediaCard({super.key, required this.item, this.rankNumber});

  @override
  State<HoverMediaCard> createState() => _HoverMediaCardState();
}

class _HoverMediaCardState extends State<HoverMediaCard> {
  bool _isHovered = false;

  String get _genresText {
    final names = widget.item.genreIds
        .map((id) => TmdbService.genreMap[id])
        .whereType<String>()
        .take(2)
        .toList();
    return names.isEmpty ? 'Entretenimiento' : names.join(' • ');
  }

  @override
  Widget build(BuildContext context) {
    final catalogCtrl = context.read<CatalogController>();

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        setState(() => _isHovered = true);
        catalogCtrl.ensureRuntimeLoaded(widget.item);
      },
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => MediaDetailView(item: widget.item)),
          );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: _isHovered ? 270 : 195,
          margin: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            color: AppColors.surfaceHover,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: _isHovered ? AppColors.crunchyOrange : Colors.white10,
              width: _isHovered ? 1.5 : 1,
            ),
            boxShadow: _isHovered
                ? [BoxShadow(color: AppColors.netflixRed.withValues(alpha: 0.35), blurRadius: 16)]
                : [],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Póster
                if (widget.item.posterPath.isNotEmpty)
                  Image.network(
                    '${ApiConstants.imageBaseUrl}${widget.item.posterPath}',
                    fit: BoxFit.cover,
                  ),

                // Número Top 10
                if (widget.rankNumber != null)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.netflixRed,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '#${widget.rankNumber}',
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
                      ),
                    ),
                  ),

                // Viñeta Hover con Sinopsis, Duración y Género
                if (_isHovered)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.96),
                          Colors.black.withValues(alpha: 0.85),
                          Colors.black.withValues(alpha: 0.45),
                        ],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          widget.item.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.star, color: AppColors.crunchyOrange, size: 14),
                            const SizedBox(width: 4),
                            Text(
                              widget.item.voteAverage.toStringAsFixed(1),
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 10),
                            const Icon(Icons.access_time, color: Colors.white70, size: 13),
                            const SizedBox(width: 4),
                            Text(
                              widget.item.runtimeFormatted,
                              style: const TextStyle(fontSize: 12, color: Colors.white70),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _genresText,
                          style: const TextStyle(
                            color: AppColors.crunchyOrange,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.item.overview,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.3),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: const [
                            Icon(Icons.play_circle_fill, color: AppColors.netflixRed, size: 22),
                            SizedBox(width: 6),
                            Text('Clic para ver detalle', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                  )
                else
                  // Pie normal con nombre de la película
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [Colors.black, Colors.transparent],
                        ),
                      ),
                      child: Text(
                        widget.item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}