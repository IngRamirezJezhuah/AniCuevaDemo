import 'package:flutter/material.dart';
import '../models/media_item_model.dart';
import '../services/tmdb_service.dart';
import '../services/local_storage_service.dart';

class CatalogController extends ChangeNotifier {
  final TmdbService _tmdbService = TmdbService();
  final LocalStorageService _storage = LocalStorageService();

  List<MediaItemModel> _catalog = [];
  List<int> _favoriteIds = [];
  bool isLoading = false;

  // Filtros de la Navbar
  String activeTab = 'inicio'; // 'inicio', 'movie', 'tv', 'parati'
  int? selectedGenreId;

  List<MediaItemModel> get fullCatalog => _catalog;
  List<int> get favoriteIds => _favoriteIds;

  List<MediaItemModel> get featuredItems {
    final featured = _catalog.where((m) => m.isFeatured).toList();
    return featured.isNotEmpty ? featured : _catalog.take(5).toList();
  }

  List<MediaItemModel> get topTenItems => _catalog.take(10).toList();

  List<MediaItemModel> get filteredCatalog {
    return _catalog.where((item) {
      if (activeTab == 'movie' && item.mediaType != 'movie') return false;
      if (activeTab == 'tv' && item.mediaType != 'tv') return false;
      if (activeTab == 'parati' && !_favoriteIds.contains(item.id)) return false;
      if (selectedGenreId != null && !item.genreIds.contains(selectedGenreId)) {
        return false;
      }
      return true;
    }).toList();
  }

  Future<void> initCatalog() async {
    isLoading = true;
    notifyListeners();

    _favoriteIds = await _storage.loadFavorites();
    final saved = await _storage.loadCatalog();

    if (saved.isNotEmpty) {
      _catalog = saved;
    } else {
      // Primera carga desde TMDB si no hay cartelera guardada localmente
      final trending = await _tmdbService.fetchTrending();
      for (int i = 0; i < trending.length && i < 4; i++) {
        trending[i].isFeatured = true;
      }
      _catalog = trending;
      await _storage.saveCatalog(_catalog);
    }

    isLoading = false;
    notifyListeners();
  }

  void setTab(String tab) {
    activeTab = tab;
    if (tab != 'genero') selectedGenreId = null;
    notifyListeners();
  }

  void setGenre(int? genreId) {
    selectedGenreId = genreId;
    notifyListeners();
  }

  Future<void> toggleFavorite(int mediaId) async {
    if (_favoriteIds.contains(mediaId)) {
      _favoriteIds.remove(mediaId);
    } else {
      _favoriteIds.add(mediaId);
    }
    await _storage.saveFavorites(_favoriteIds);
    notifyListeners();
  }

  // --- Acciones exclusivas del ROOT ---
  Future<List<MediaItemModel>> searchTmdbForAdmin(String query) {
    return _tmdbService.searchMulti(query);
  }

  Future<void> addOrUpdateMediaInCatalog(MediaItemModel item) async {
    final index = _catalog.indexWhere((e) => e.id == item.id);
    if (index >= 0) {
      _catalog[index] = item;
    } else {
      item.runtimeFormatted = await _tmdbService.fetchRuntime(item.id, item.mediaType);
      _catalog.insert(0, item);
    }
    await _storage.saveCatalog(_catalog);
    notifyListeners();
  }

  Future<void> removeMediaFromCatalog(int id) async {
    _catalog.removeWhere((e) => e.id == id);
    await _storage.saveCatalog(_catalog);
    notifyListeners();
  }

  Future<void> toggleFeatured(int id) async {
    final index = _catalog.indexWhere((e) => e.id == id);
    if (index >= 0) {
      _catalog[index].isFeatured = !_catalog[index].isFeatured;
      await _storage.saveCatalog(_catalog);
      notifyListeners();
    }
  }

  // Carga bajo demanda de duración real para la tarjeta hover
  Future<void> ensureRuntimeLoaded(MediaItemModel item) async {
    if (item.runtimeFormatted == '1h 55m') {
      item.runtimeFormatted = await _tmdbService.fetchRuntime(item.id, item.mediaType);
      notifyListeners();
    }
  }
}