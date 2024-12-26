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
    return RatingReview(
      reviewId: json['reviewId'],
      bookingId: json['bookingId'],
      providerId: json['providerId'],
      userId: json['userId'],
      rating: json['rating'].toDouble(),
      reviewText: json['reviewText'],
      createdAt:
          json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'reviewId': reviewId,
      'bookingId': bookingId,
      'providerId': providerId,
      'userId': userId,
      'rating': rating,
      'reviewText': reviewText,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
