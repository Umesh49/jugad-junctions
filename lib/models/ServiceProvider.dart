class ServiceProvider {
  final int? providerId;
  final String name;
  final String? phone;
  final String? email;
  final String speciality; // Updated from List<String> to String
  final String? profileImage;
  final double? rating;
  final double? price;
  final int? experience;
  final int? reviews;
  final int? serviceId;
  final DateTime? createdAt;
  late final double? averageRating;
  late final int? reviewCount;

  ServiceProvider({
    this.providerId,
    required this.name,
    this.phone,
    this.email,
    required this.speciality, // Updated from specialities to speciality
    this.profileImage,
    this.rating,
    this.price,
    this.experience,
    this.reviews,
    this.serviceId,
    this.createdAt,
    this.averageRating,
    this.reviewCount,
  });

  factory ServiceProvider.fromJson(Map<String, dynamic> json) {
    try {
      return ServiceProvider(
        providerId: json['providerId'],
        name: json['name'] ?? '',
        phone: json['phone'],
        email: json['email'],
        speciality: json['speciality'] ??
            'No specialities listed', // Static text for speciality
        profileImage: json['profileImage'],
        rating: _parseDouble(json['rating']),
        price: _parseDouble(json['price']),
        experience: json['experience'],
        reviews: json['reviews'],
        serviceId: json['serviceId'],
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'])
            : null,
        averageRating: _parseDouble(json['averageRating']),
        reviewCount: json['reviewCount'],
      );
    } catch (e) {
      print('Error parsing ServiceProvider: $e');
      rethrow;
    }
  }

  // Helper method to safely parse doubles
  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'providerId': providerId,
      'name': name,
      'phone': phone,
      'email': email,
      'speciality':
          speciality, // Updated to reflect single string for speciality
      'profileImage': profileImage,
      'rating': rating,
      'price': price,
      'experience': experience,
      'reviews': reviews,
      'serviceId': serviceId,
      'createdAt': createdAt?.toIso8601String(),
      'averageRating': averageRating,
      'reviewCount': reviewCount,
    };
  }

  // Helper method to get display name or default
  String get displayName => name.isNotEmpty ? name : 'Unknown Provider';

  // Helper method to get formatted rating
  String get formattedRating =>
      averageRating != null ? averageRating!.toStringAsFixed(1) : 'N/A';

  // Helper method to get reviews text
  String get reviewsText =>
      '${reviewCount ?? 0} ${reviewCount == 1 ? 'Review' : 'Reviews'}';
}
