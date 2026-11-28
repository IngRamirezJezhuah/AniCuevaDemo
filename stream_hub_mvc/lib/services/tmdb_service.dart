import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/api_constants.dart';
import '../models/media_item_model.dart';

class TmdbService {
  // Mapa estándar de géneros TMDB para mostrar nombres en la viñeta hover
  static const Map<int, String> genreMap = {
    28: 'Acción',
    12: 'Aventura',
    16: 'Animación',
    35: 'Comedia',
    80: 'Crimen',
    99: 'Documental',
    18: 'Drama',
    10751: 'Familia',
    14: 'Fantasía',
    27: 'Terror',
    10749: 'Romance',
    878: 'Ciencia Ficción',
    53: 'Suspenso',
    10759: 'Acción y Aventura',
    10765: 'Sci-Fi & Fantasy',
  };

  Future<List<MediaItemModel>> fetchTrending() async {
    final uri = Uri.parse(
        '${ApiConstants.baseUrl}/trending/all/week?api_key=${ApiConstants.apiKey}&language=${ApiConstants.language}');
    final res = await http.get(uri);
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body)['results'] as List;
      return data
          .where((e) => e['media_type'] == 'movie' || e['media_type'] == 'tv')
          .map((e) => MediaItemModel.fromTmdbJson(e))
          .toList();
    }
    throw Exception('Error al cargar tendencias de TMDB');
  }

  Future<List<MediaItemModel>> searchMulti(String query) async {
    final uri = Uri.parse(
        '${ApiConstants.baseUrl}/search/multi?api_key=${ApiConstants.apiKey}&language=${ApiConstants.language}&query=${Uri.encodeComponent(query)}');
    final res = await http.get(uri);
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body)['results'] as List;
      return data
          .where((e) => e['media_type'] == 'movie' || e['media_type'] == 'tv')
          .map((e) => MediaItemModel.fromTmdbJson(e))
          .toList();
    }
    return [];
  }

  Future<String> fetchRuntime(int id, String mediaType) async {
    final endpoint = mediaType == 'tv' ? 'tv' : 'movie';
    final uri = Uri.parse(
        '${ApiConstants.baseUrl}/$endpoint/$id?api_key=${ApiConstants.apiKey}&language=${ApiConstants.language}');
    final res = await http.get(uri);
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      if (mediaType == 'movie' && data['runtime'] != null && data['runtime'] > 0) {
        final int mins = data['runtime'];
        return '${mins ~/ 60}h ${mins % 60}m';
      } else if (mediaType == 'tv' && data['number_of_seasons'] != null) {
        return '${data['number_of_seasons']} Temp.';
      }
    }
    return '2h 00m';
  }
}