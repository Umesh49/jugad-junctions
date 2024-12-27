import 'RatingReview.dart';
import 'Schedule.dart'; // Import the Schedule class

class ServiceProvider {
  final int? providerId;
  final String name;
  final String? phone;
  final String? email;
  final String speciality;
  final String? profileImage;
  final double? rating;
  final double? price;
  final int? experience;
  final int? reviews;
  final int? serviceId;
  final DateTime? createdAt;
  late final double? averageRating;
  late final int? reviewCount;
  late final List<RatingReview> recentReviews; // Added field for recent reviews
  late final List<String>
      recentWorks; // Added field for past works (photo URLs)
  late final List<Schedule> schedules; // A list of schedules for this provider

  ServiceProvider({
    this.providerId,
    required this.name,
    this.phone,
    this.email,
    required this.speciality,
    this.profileImage,
    this.rating,
    this.price,
    this.experience,
    this.reviews,
    this.serviceId,
    this.createdAt,
    this.averageRating,
    this.reviewCount,
    this.recentReviews = const [], // Default empty list for reviews
    this.recentWorks = const [], // Default empty list for works
    this.schedules = const [], // Default empty list for schedules
  });

  factory ServiceProvider.fromJson(Map<String, dynamic> json) {
    try {
      return ServiceProvider(
        providerId: json['providerId'],
        name: json['name'] ?? '',
        phone: json['phone'],
        email: json['email'],
        speciality: json['speciality'] ?? 'No specialities listed',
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
        recentReviews: (json['recentReviews'] as List? ?? [])
            .map((review) => RatingReview.fromJson(review))
            .toList(),
        recentWorks: (json['recentWorks'] as List? ?? [])
            .map((work) => work.toString())
            .toList(),
        schedules: (json['schedules'] as List? ?? [])
            .map((schedule) => Schedule.fromJson(schedule))
            .toList(),
      );
    } catch (e) {
      print('Error parsing ServiceProvider: $e');
      rethrow;
    }
  }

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
      'speciality': speciality,
      'profileImage': profileImage,
      'rating': rating,
      'price': price,
      'experience': experience,
      'reviews': reviews,
      'serviceId': serviceId,
      'createdAt': createdAt?.toIso8601String(),
      'averageRating': averageRating,
      'reviewCount': reviewCount,
      'recentReviews': recentReviews.map((review) => review.toJson()).toList(),
      'recentWorks': recentWorks,
      'schedules': schedules.map((schedule) => schedule.toJson()).toList(),
    };
  }

  String get displayName => name.isNotEmpty ? name : 'Unknown Provider';
  String get formattedRating =>
      averageRating != null ? averageRating!.toStringAsFixed(1) : 'N/A';
  String get reviewsText =>
      '${reviewCount ?? 0} ${reviewCount == 1 ? 'Review' : 'Reviews'}';

  // Get availability for a given day (from 9 AM to 9 PM)
  String getAvailability(DateTime date) {
    final schedule = schedules.firstWhere(
      (schedule) => schedule.availableDate.isAtSameMomentAs(date),
      orElse: () => Schedule.initialize(providerId!, date),
    );

    if (schedule.slots.every((slot) => slot)) {
      return 'Not Available'; // All slots are booked
    } else {
      final availableSlots = schedule.getAvailableSlots();
      if (availableSlots.isEmpty) {
        return 'No available slots'; // No available slots left
      } else {
        return 'Available slots: ${availableSlots.map((index) => '${9 + index} AM').join(', ')}';
      }
    }
  }
}
