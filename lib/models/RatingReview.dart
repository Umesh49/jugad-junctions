class RatingReview {
  final int? reviewId;
  final int bookingId;
  final int providerId;
  final int userId;
  final double rating;
  final String? reviewText;
  final DateTime? createdAt;

  RatingReview({
    this.reviewId,
    required this.bookingId,
    required this.providerId,
    required this.userId,
    required this.rating,
    this.reviewText,
    this.createdAt,
  });

  factory RatingReview.fromJson(Map<String, dynamic> json) {
    try {
      return RatingReview(
        reviewId: json['reviewId'] as int?,
        bookingId: json['bookingId'] as int? ?? 0,
        providerId: json['providerId'] as int? ?? 0,
        userId: json['userId'] as int? ?? 0,
        rating: _parseDouble(json['rating']) ?? 0.0,
        reviewText: json['reviewText'] as String?,
        createdAt: json['createdAt'] != null
            ? DateTime.tryParse(json['createdAt'])
            : null,
      );
    } catch (e, stack) {
      print('Error parsing RatingReview: $e\n$stack');
      // Return a default review instead of throwing
      return RatingReview(
        bookingId: 0,
        providerId: 0,
        userId: 0,
        rating: 0.0,
      );
    }
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  Map<String, dynamic> toJson() => {
        'reviewId': reviewId,
        'bookingId': bookingId,
        'providerId': providerId,
        'userId': userId,
        'rating': rating,
        'reviewText': reviewText,
        'createdAt': createdAt?.toIso8601String(),
      };
}
