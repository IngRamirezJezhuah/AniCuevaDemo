import 'package:flutter/material.dart';
import '../models/review_model.dart';
import '../services/local_storage_service.dart';

class ReviewController extends ChangeNotifier {
  final LocalStorageService _storage = LocalStorageService();
  List<ReviewModel> _reviews = [];

  Future<void> initReviews() async {
    _reviews = await _storage.loadReviews();
    notifyListeners();
  }

  List<ReviewModel> getReviewsForMedia(int mediaId) {
    return _reviews.where((r) => r.mediaId == mediaId).toList();
  }

  Future<void> addReview(ReviewModel review) async {
    _reviews.insert(0, review);
    await _storage.saveReviews(_reviews);
    notifyListeners();
  }

  Future<void> deleteReview(String reviewId) async {
    _reviews.removeWhere((r) => r.id == reviewId);
    await _storage.saveReviews(_reviews);
    notifyListeners();
  }
}