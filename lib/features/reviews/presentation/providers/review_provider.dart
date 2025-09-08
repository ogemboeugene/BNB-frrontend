import 'package:flutter/foundation.dart';
import '../../data/models/review.dart';
import '../../data/services/review_service.dart';
import '../../../../core/errors/exceptions.dart';

/// Provider for managing review state and operations
class ReviewProvider extends ChangeNotifier {
  final ReviewService _reviewService = ReviewService();

  // Reviews state
  List<Review> _reviews = [];
  ReviewMeta? _reviewMeta;
  ReviewStats? _reviewStats;
  List<Review> _userReviews = [];

  // Loading states
  bool _isLoading = false;
  bool _isCreatingReview = false;
  bool _isUpdatingReview = false;
  bool _isDeletingReview = false;
  bool _isLoadingStats = false;
  bool _isLoadingUserReviews = false;

  // Error states
  String? _error;
  String? _createError;
  String? _updateError;
  String? _deleteError;

  // Pagination
  int _currentPage = 1;
  bool _hasMorePages = true;

  // Getters
  List<Review> get reviews => List.unmodifiable(_reviews);
  ReviewMeta? get reviewMeta => _reviewMeta;
  ReviewStats? get reviewStats => _reviewStats;
  List<Review> get userReviews => List.unmodifiable(_userReviews);

  bool get isLoading => _isLoading;
  bool get isCreatingReview => _isCreatingReview;
  bool get isUpdatingReview => _isUpdatingReview;
  bool get isDeletingReview => _isDeletingReview;
  bool get isLoadingStats => _isLoadingStats;
  bool get isLoadingUserReviews => _isLoadingUserReviews;

  String? get error => _error;
  String? get createError => _createError;
  String? get updateError => _updateError;
  String? get deleteError => _deleteError;

  int get currentPage => _currentPage;
  bool get hasMorePages => _hasMorePages;

  /// Clear all errors
  void clearErrors() {
    _error = null;
    _createError = null;
    _updateError = null;
    _deleteError = null;
    notifyListeners();
  }

  /// Clear all data and reset state
  void clearData() {
    _reviews.clear();
    _reviewMeta = null;
    _reviewStats = null;
    _userReviews.clear();
    _currentPage = 1;
    _hasMorePages = true;
    clearErrors();
    notifyListeners();
  }

  /// Load reviews for a specific BNB property
  Future<void> loadPropertyReviews(
    int bnbId, {
    bool refresh = false,
    int perPage = 15,
  }) async {
    if (refresh) {
      _currentPage = 1;
      _hasMorePages = true;
      _reviews.clear();
    }

    if (!_hasMorePages && !refresh) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _reviewService.getPropertyReviews(
        bnbId,
        page: _currentPage,
        perPage: perPage,
      );

      if (refresh) {
        _reviews = response.data;
      } else {
        _reviews.addAll(response.data);
      }

      _reviewMeta = response.meta;
      _currentPage = response.meta.currentPage + 1;
      _hasMorePages = response.meta.currentPage < response.meta.lastPage;

    } catch (e) {
      _error = e is ApiException ? e.message : 'Failed to load reviews';
      if (kDebugMode) {
        print('Error loading property reviews: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Create a new review
  Future<bool> createReview(int bnbId, ReviewRequest request) async {
    _isCreatingReview = true;
    _createError = null;
    notifyListeners();

    try {
      final review = await _reviewService.createReview(bnbId, request);
      
      // Add the new review to the beginning of the list
      _reviews.insert(0, review);
      
      // Update review count if meta exists
      if (_reviewMeta != null) {
        _reviewMeta = _reviewMeta!.copyWith(
          total: _reviewMeta!.total + 1,
        );
      }

      // Refresh stats if they exist
      if (_reviewStats != null) {
        await loadReviewStats(bnbId);
      }

      return true;
    } catch (e) {
      _createError = e is ApiException ? e.message : 'Failed to create review';
      if (kDebugMode) {
        print('Error creating review: $e');
      }
      return false;
    } finally {
      _isCreatingReview = false;
      notifyListeners();
    }
  }

  /// Update an existing review
  Future<bool> updateReview(int reviewId, ReviewUpdateRequest request) async {
    _isUpdatingReview = true;
    _updateError = null;
    notifyListeners();

    try {
      final updatedReview = await _reviewService.updateReview(reviewId, request);
      
      // Update the review in the list
      final index = _reviews.indexWhere((r) => r.id == reviewId);
      if (index != -1) {
        _reviews[index] = updatedReview;
      }

      // Update in user reviews if present
      final userIndex = _userReviews.indexWhere((r) => r.id == reviewId);
      if (userIndex != -1) {
        _userReviews[userIndex] = updatedReview;
      }

      return true;
    } catch (e) {
      _updateError = e is ApiException ? e.message : 'Failed to update review';
      if (kDebugMode) {
        print('Error updating review: $e');
      }
      return false;
    } finally {
      _isUpdatingReview = false;
      notifyListeners();
    }
  }

  /// Delete a review
  Future<bool> deleteReview(int reviewId) async {
    _isDeletingReview = true;
    _deleteError = null;
    notifyListeners();

    try {
      await _reviewService.deleteReview(reviewId);
      
      // Remove the review from the list
      _reviews.removeWhere((r) => r.id == reviewId);
      
      // Remove from user reviews if present
      _userReviews.removeWhere((r) => r.id == reviewId);
      
      // Update review count if meta exists
      if (_reviewMeta != null) {
        _reviewMeta = _reviewMeta!.copyWith(
          total: _reviewMeta!.total - 1,
        );
      }

      return true;
    } catch (e) {
      _deleteError = e is ApiException ? e.message : 'Failed to delete review';
      if (kDebugMode) {
        print('Error deleting review: $e');
      }
      return false;
    } finally {
      _isDeletingReview = false;
      notifyListeners();
    }
  }

  /// Load review statistics for a BNB property
  Future<void> loadReviewStats(int bnbId) async {
    _isLoadingStats = true;
    notifyListeners();

    try {
      _reviewStats = await _reviewService.getReviewStats(bnbId);
    } catch (e) {
      if (kDebugMode) {
        print('Error loading review stats: $e');
      }
    } finally {
      _isLoadingStats = false;
      notifyListeners();
    }
  }

  /// Load user's own reviews
  Future<void> loadUserReviews({
    bool refresh = false,
    int perPage = 15,
  }) async {
    if (refresh) {
      _userReviews.clear();
    }

    _isLoadingUserReviews = true;
    notifyListeners();

    try {
      final reviews = await _reviewService.getUserReviews(
        page: refresh ? 1 : (_userReviews.length ~/ perPage) + 1,
        perPage: perPage,
      );

      if (refresh) {
        _userReviews = reviews;
      } else {
        _userReviews.addAll(reviews);
      }

    } catch (e) {
      if (kDebugMode) {
        print('Error loading user reviews: $e');
      }
    } finally {
      _isLoadingUserReviews = false;
      notifyListeners();
    }
  }

  /// Check if user can review a specific BNB
  Future<bool> canUserReview(int bnbId) async {
    try {
      return await _reviewService.canUserReview(bnbId);
    } catch (e) {
      if (kDebugMode) {
        print('Error checking review eligibility: $e');
      }
      return false;
    }
  }

  /// Report a review as inappropriate
  Future<bool> reportReview(int reviewId, String reason) async {
    try {
      await _reviewService.reportReview(reviewId, reason);
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Error reporting review: $e');
      }
      return false;
    }
  }

  /// Get average rating from current reviews
  double get averageRating {
    if (_reviews.isEmpty) return 0.0;
    final sum = _reviews.fold<int>(0, (sum, review) => sum + review.rating);
    return sum / _reviews.length;
  }

  /// Get rating distribution for current reviews
  Map<int, int> get ratingDistribution {
    final distribution = <int, int>{1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    for (final review in _reviews) {
      distribution[review.rating] = (distribution[review.rating] ?? 0) + 1;
    }
    return distribution;
  }

  /// Get reviews by rating
  List<Review> getReviewsByRating(int rating) {
    return _reviews.where((review) => review.rating == rating).toList();
  }

  /// Get recent reviews (last 30 days)
  List<Review> get recentReviews {
    final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
    return _reviews
        .where((review) => 
            review.createdAt != null && 
            review.createdAt!.isAfter(thirtyDaysAgo))
        .toList();
  }
}

/// Extension for copying ReviewMeta with new values
extension ReviewMetaCopyWith on ReviewMeta {
  ReviewMeta copyWith({
    int? currentPage,
    int? lastPage,
    int? perPage,
    int? total,
    ReviewBnbInfo? bnbInfo,
  }) {
    return ReviewMeta(
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      perPage: perPage ?? this.perPage,
      total: total ?? this.total,
      bnbInfo: bnbInfo ?? this.bnbInfo,
    );
  }
}