class ReviewModel {
  final String id;
  final int mediaId;
  final String authorName;
  final String mediaOutlet;
  final String headline;
  final String content;
  final double rating; // 1.0 a 5.0
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.mediaId,
    required this.authorName,
    required this.mediaOutlet,
    required this.headline,
    required this.content,
    required this.rating,
    required this.createdAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) => ReviewModel(
        id: json['id'],
        mediaId: json['mediaId'],
        authorName: json['authorName'],
        mediaOutlet: json['mediaOutlet'],
        headline: json['headline'],
        content: json['content'],
        rating: (json['rating'] as num).toDouble(),
        createdAt: DateTime.parse(json['createdAt']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'mediaId': mediaId,
        'authorName': authorName,
        'mediaOutlet': mediaOutlet,
        'headline': headline,
        'content': content,
        'rating': rating,
        'createdAt': createdAt.toIso8601String(),
      };
}