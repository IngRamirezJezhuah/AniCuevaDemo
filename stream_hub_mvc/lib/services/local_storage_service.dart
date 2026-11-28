import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/media_item_model.dart';
import '../models/review_model.dart';

class LocalStorageService {
  static const String _catalogKey = 'local_curated_catalog';
  static const String _reviewsKey = 'local_critic_reviews';
  static const String _favoritesKey = 'local_user_favorites';

  Future<void> saveCatalog(List<MediaItemModel> items) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(_catalogKey, encoded);
  }

  Future<List<MediaItemModel>> loadCatalog() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_catalogKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list.map((e) {
      final item = MediaItemModel.fromTmdbJson(e, defaultType: e['media_type'] ?? 'movie');
      item.runtimeFormatted = e['runtimeFormatted'] ?? '2h 00m';
      item.isFeatured = e['isFeatured'] ?? false;
      return item;
    }).toList();
  }

  Future<void> saveReviews(List<ReviewModel> reviews) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(reviews.map((e) => e.toJson()).toList());
    await prefs.setString(_reviewsKey, encoded);
  }

  Future<List<ReviewModel>> loadReviews() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_reviewsKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list.map((e) => ReviewModel.fromJson(e)).toList();
  }

  Future<void> saveFavorites(List<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_favoritesKey, ids.map((e) => e.toString()).toList());
  }

  Future<List<int>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_favoritesKey) ?? [];
    return list.map((e) => int.parse(e)).toList();
  }
}