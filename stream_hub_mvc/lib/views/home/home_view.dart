import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/catalog_controller.dart';
import 'widgets/web_navbar.dart';
import 'widgets/hero_carousel.dart';
import 'widgets/top_ten_section.dart';
import 'widgets/hover_media_card.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final catalogCtrl = context.watch<CatalogController>();

    return Scaffold(
      body: Column(
        children: [
          const WebNavbar(),
          Expanded(
            child: catalogCtrl.isLoading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 48),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (catalogCtrl.activeTab == 'inicio' && catalogCtrl.selectedGenreId == null) ...[
                          HeroCarousel(items: catalogCtrl.featuredItems),
                          const SizedBox(height: 16),
                          TopTenSection(items: catalogCtrl.topTenItems),
                          const SizedBox(height: 24),
                        ],
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                          child: Text(
                            'Cartelera Completa',
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                        ),
                        if (catalogCtrl.filteredCatalog.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(32),
                            child: Text('No hay títulos en esta sección todavía.'),
                          )
                        else
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                            child: Wrap(
                              runSpacing: 20,
                              children: catalogCtrl.filteredCatalog
                                  .map((item) => SizedBox(
                                        height: 290,
                                        child: HoverMediaCard(item: item),
                                      ))
                                  .toList(),
                            ),
                          ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}