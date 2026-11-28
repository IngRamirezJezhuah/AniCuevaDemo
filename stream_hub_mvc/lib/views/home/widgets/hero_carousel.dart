import 'package:flutter/material.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/media_item_model.dart';
import '../../detail/media_detail_view.dart';

class HeroCarousel extends StatefulWidget {
  final List<MediaItemModel> items;
  const HeroCarousel({super.key, required this.items});

  @override
  State<HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<HeroCarousel> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 440,
      child: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: widget.items.length,
            onPageChanged: (i) => setState(() => _currentIndex = i),
            itemBuilder: (context, index) {
              final item = widget.items[index];
              return Stack(
                fit: StackFit.expand,
                children: [
                  if (item.backdropPath.isNotEmpty)
                    Image.network(
                      '${ApiConstants.backdropBaseUrl}${item.backdropPath}',
                      fit: BoxFit.cover,
                    ),
                  // Degradado estilo Netflix + Crunchyroll
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          AppColors.background,
                          AppColors.background.withValues(alpha: 0.7),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [AppColors.background, Colors.transparent],
                        stops: [0.0, 0.35],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 40),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.crunchyOrange,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            item.mediaType == 'tv' ? 'SERIE DESTACADA' : 'PELÍCULA DESTACADA',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: 550,
                          child: Text(
                            item.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w900, height: 1.1),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: 520,
                          child: Text(
                            item.overview,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.netflixRed,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => MediaDetailView(item: item)),
                                );
                              },
                              icon: const Icon(Icons.play_arrow),
                              label: const Text('Ver ahora', style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                            const SizedBox(width: 14),
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: Colors.white54),
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => MediaDetailView(item: item)),
                                );
                              },
                              icon: const Icon(Icons.info_outline),
                              label: const Text('Más información'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          // Flechas laterales del carrusel
          if (_currentIndex > 0)
            Positioned(
              left: 10,
              top: 190,
              child: IconButton(
                icon: const Icon(Icons.chevron_left, size: 40, color: Colors.white),
                onPressed: () => _pageController.previousPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOut,
                ),
              ),
            ),
          if (_currentIndex < widget.items.length - 1)
            Positioned(
              right: 10,
              top: 190,
              child: IconButton(
                icon: const Icon(Icons.chevron_right, size: 40, color: Colors.white),
                onPressed: () => _pageController.nextPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOut,
                ),
              ),
            ),
        ],
      ),
    );
  }
}