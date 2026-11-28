class MediaItemModel {
  final int id;
  final String title;
  final String overview;
  final String posterPath;
  final String backdropPath;
  final double voteAverage;
  final String mediaType; // 'movie' o 'tv'
  final List<int> genreIds;
  final String releaseDate;
  String runtimeFormatted; // Ej. "2h 14m" (se llena al pedir detalle)
  bool isFeatured;         // Controlado por el Root para el carrusel principal

  MediaItemModel({
    required this.id,
    required this.title,
    required this.overview,
    required this.posterPath,
    required this.backdropPath,
    required this.voteAverage,
    required this.mediaType,
    required this.genreIds,
    required this.releaseDate,
    this.runtimeFormatted = '1h 55m',
    this.isFeatured = false,
  });

  factory MediaItemModel.fromTmdbJson(Map<String, dynamic> json, {String defaultType = 'movie'}) {
    return MediaItemModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? json['name'] ?? 'Sin título',
      overview: (json['overview'] != null && json['overview'].toString().isNotEmpty)
          ? json['overview']
          : 'Sin sinopsis disponible en español.',
      posterPath: json['poster_path'] ?? '',
      backdropPath: json['backdrop_path'] ?? json['poster_path'] ?? '',
      voteAverage: (json['vote_average'] ?? 0.0).toDouble(),
      mediaType: json['media_type'] ?? defaultType,
      genreIds: List<int>.from(json['genre_ids'] ?? []),
      releaseDate: json['release_date'] ?? json['first_air_date'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'overview': overview,
        'poster_path': posterPath,
        'backdrop_path': backdropPath,
        'vote_average': voteAverage,
        'media_type': mediaType,
        'genre_ids': genreIds,
        'release_date': releaseDate,
        'runtimeFormatted': runtimeFormatted,
        'isFeatured': isFeatured,
      };
}