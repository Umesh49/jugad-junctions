// class Address {
//   final int? addressId;
//   final String street;
//   final String city;
//   final String state;
//   final String postalCode;
//   final String country;
//
//   Address({
//     this.addressId,
//     required this.street,
//     required this.city,
//     required this.state,
//     required this.postalCode,
//     required this.country,
//   });
//
//   factory Address.fromJson(Map<String, dynamic> json) {
//     return Address(
//       addressId: json['addressId'],
//       street: json['street'],
//       city: json['city'],
//       state: json['state'],
//       postalCode: json['postalCode'],
//       country: json['country'],
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       'addressId': addressId,
//       'street': street,
//       'city': city,
//       'state': state,
//       'postalCode': postalCode,
//       'country': country,
//     };
//   }
// }
// import 'package:flutter/material.dart';
//
// class Booking {
//   final int? bookingId;
//   final int userId;
//   final int serviceId;
//   final int providerId;
//   final DateTime bookingDate;
//   String status; // "pending", "confirmed", "cancelled"
//   final double totalPrice;
//
//   Booking({
//     this.bookingId,
//     required this.userId,
//     required this.serviceId,
//     required this.providerId,
//     required this.bookingDate,
//     required this.status,
//     required this.totalPrice,
//   });
//
//   // Factory method to create a Booking instance from JSON
//   factory Booking.fromJson(Map<String, dynamic> json) {
//     try {
//       return Booking(
//         bookingId: json['bookingId'],
//         userId: json['userId'],
//         serviceId: json['serviceId'],
//         providerId: json['providerId'],
//         bookingDate: DateTime.parse(json['bookingDate']), // Parsing directly
//         status: json['status'],
//         totalPrice: json['totalPrice'].toDouble(),
//       );
//     } catch (e) {
//       throw FormatException(
//           'Invalid date format for bookingDate: ${json['bookingDate']}');
//     }
//   }
//
//   // Convert a Booking instance to JSON
//   Map<String, dynamic> toJson() {
//     return {
//       'bookingId': bookingId,
//       'userId': userId,
//       'serviceId': serviceId,
//       'providerId': providerId,
//       'bookingDate': bookingDate.toIso8601String(),
//       'status': status,
//       'totalPrice': totalPrice,
//     };
//   }
//
//   // Create a booking
//   static Booking createBooking({
//     required int userId,
//     required int serviceId,
//     required int providerId,
//     required DateTime bookingDate,
//     required double totalPrice,
//   }) {
//     return Booking(
//       userId: userId,
//       serviceId: serviceId,
//       providerId: providerId,
//       bookingDate: bookingDate,
//       status: "confirmed",
//       totalPrice: totalPrice,
//     );
//   }
//
//   // Check if a slot is booked
//   static bool isSlotBooked(List<Booking> bookings, DateTime date, String time) {
//     for (var booking in bookings) {
//       if (booking.bookingDate.day == date.day &&
//           _formatTime(booking.bookingDate) == time &&
//           booking.status == "confirmed") {
//         return true;
//       }
//     }
//     return false;
//   }
//
//   // Format time from a DateTime
//   static String _formatTime(DateTime dateTime) {
//     final time = TimeOfDay.fromDateTime(dateTime);
//     return "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}";
//   }
// }
//
// // Utility function to parse time in formats like "2:30 PM" or "14:30"
// TimeOfDay _parseTime(String time) {
//   final format = RegExp(r'(\d{1,2}):(\d{2})\s?(AM|PM)?');
//   final match = format.firstMatch(time);
//
//   if (match != null) {
//     int hour = int.parse(match.group(1)!);
//     int minute = int.parse(match.group(2)!);
//     String? meridian = match.group(3);
//
//     if (meridian != null) {
//       if (meridian.toUpperCase() == 'PM' && hour != 12) hour += 12;
//       if (meridian.toUpperCase() == 'AM' && hour == 12) hour = 0;
//     }
//
//     return TimeOfDay(hour: hour, minute: minute);
//   }
//
//   throw FormatException('Invalid time format: $time');
// }
// import 'Service.dart';
//
// class Category {
//   final int? categoryId; // Keep categoryId as is
//   final String name;
//   final String? description;
//   final String? icon;
//   final DateTime? createdAt;
//   final List<Service> services;
//
//   Category({
//     this.categoryId,
//     required this.name,
//     this.description,
//     this.icon,
//     this.createdAt,
//     this.services = const [],
//   });
//
//   factory Category.fromJson(Map<String, dynamic> json) {
//     var servicesList = json['services'] as List<dynamic>?;
//     List<Service> services = servicesList != null
//         ? servicesList.map((service) => Service.fromJson(service)).toList()
//         : [];
//
//     return Category(
//       categoryId: json['categoryId'], // Keep categoryId as is
//       name: json['name'],
//       description: json['description'],
//       icon: json['icon'],
//       createdAt:
//       json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
//       services: services,
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       'categoryId': categoryId, // Keep categoryId as is
//       'name': name,
//       'description': description,
//       'icon': icon,
//       'createdAt': createdAt?.toIso8601String(),
//       'services': services.map((service) => service.toJson()).toList(),
//     };
//   }
// }
// class Payment {
//   final int paymentId;
//   final int bookingId;
//   final int userId;
//   final String paymentDate;
//   final double amount;
//   final String status;
//   final String paymentMethod;
//
//   Payment({
//     required this.paymentId,
//     required this.bookingId,
//     required this.userId,
//     required this.paymentDate,
//     required this.amount,
//     required this.status,
//     required this.paymentMethod,
//   });
//
//   factory Payment.fromJson(Map<String, dynamic> json) {
//     return Payment(
//       paymentId: json['paymentId'],
//       bookingId: json['bookingId'],
//       userId: json['userId'],
//       paymentDate: json['paymentDate'] ?? '',
//       amount: json['amount'],
//       status: json['status'],
//       paymentMethod: json['paymentMethod'] ?? '',
//     );
//   }
//
//   // Add copyWith to update the amount
//   Payment copyWith({double? amount}) {
//     return Payment(
//       paymentId: this.paymentId,
//       bookingId: this.bookingId,
//       userId: this.userId,
//       paymentDate: this.paymentDate,
//       amount: amount ?? this.amount,
//       status: this.status,
//       paymentMethod: this.paymentMethod,
//     );
//   }
// }
// class RatingReview {
//   final int? reviewId;
//   final int bookingId;
//   final int providerId;
//   final int userId;
//   final double rating;
//   final String? reviewText;
//   final DateTime? createdAt;
//
//   RatingReview({
//     this.reviewId,
//     required this.bookingId,
//     required this.providerId,
//     required this.userId,
//     required this.rating,
//     this.reviewText,
//     this.createdAt,
//   });
//
//   factory RatingReview.fromJson(Map<String, dynamic> json) {
//     return RatingReview(
//       reviewId: json['reviewId'],
//       bookingId: json['bookingId'],
//       providerId: json['providerId'],
//       userId: json['userId'],
//       rating: json['rating'].toDouble(),
//       reviewText: json['reviewText'],
//       createdAt:
//       json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       'reviewId': reviewId,
//       'bookingId': bookingId,
//       'providerId': providerId,
//       'userId': userId,
//       'rating': rating,
//       'reviewText': reviewText,
//       'createdAt': createdAt?.toIso8601String(),
//     };
//   }
// }
// class Schedule {
//   final int? scheduleId;
//   final int providerId;
//   final DateTime availableDate;
//   final String startTime;
//   final String endTime;
//   String status; // "available", "booked"
//   final DateTime? createdAt;
//
//   Schedule({
//     this.scheduleId,
//     required this.providerId,
//     required this.availableDate,
//     required this.startTime,
//     required this.endTime,
//     required this.status,
//     this.createdAt,
//   });
//
//   // Check if the time is within the start-end slot time range
//   bool isWithinSlot(String time) {
//     DateTime startDateTime = DateTime.parse(
//         "${availableDate.toIso8601String().split("T")[0]} $startTime");
//     DateTime endDateTime = DateTime.parse(
//         "${availableDate.toIso8601String().split("T")[0]} $endTime");
//     DateTime currentTime = DateTime.parse(
//         "${availableDate.toIso8601String().split("T")[0]} $time");
//
//     return currentTime.isAtSameMomentAs(startDateTime) ||
//         (currentTime.isAfter(startDateTime) &&
//             currentTime.isBefore(endDateTime));
//   }
//
//   // Method to check if a slot is available at a specific time
//   bool isAvailableAtTime(String time) {
//     return status == "available" && isWithinSlot(time);
//   }
//
//   // Mark this schedule as booked
//   void bookSlot() {
//     status = "booked";
//   }
//
//   // Get all available schedules for a provider for a specific date
//   static List<Schedule> getAvailableSchedules(
//       List<Schedule> allSchedules, DateTime date) {
//     return allSchedules
//         .where((schedule) =>
//     schedule.availableDate.isAtSameMomentAs(date) &&
//         schedule.status == "available")
//         .toList();
//   }
// }
// import 'ServiceProvider.dart';
//
// class Service {
//   final int? serviceId;
//   final int categoryId;
//   final String name;
//   final String? description;
//   final double price;
//   final String? imageUrl;
//   final int? duration;
//   final DateTime? createdAt;
//   final List<String> features;
//   final List<ServiceProvider> providers;
//
//   Service({
//     this.serviceId,
//     required this.categoryId,
//     required this.name,
//     this.description,
//     required this.price,
//     this.imageUrl,
//     this.duration,
//     this.createdAt,
//     required this.features,
//     this.providers = const [],
//   });
//
//   factory Service.fromJson(Map<String, dynamic> json) {
//     return Service(
//       serviceId: json['serviceId'] as int?,
//       categoryId: json['categoryId'] as int,
//       name: json['name'] as String,
//       description: json['description'] as String?,
//       price: json['price'] is int
//           ? (json['price'] as int).toDouble()
//           : json['price'] as double,
//       imageUrl: json['imageUrl'] as String?,
//       duration: json['duration'] as int?,
//       createdAt: json['createdAt'] != null
//           ? DateTime.parse(json['createdAt'] as String)
//           : null,
//       features: json['features'] != null
//           ? List<String>.from(json['features'] as List)
//           : [],
//       providers: json['providers'] != null
//           ? (json['providers'] as List)
//           .map((providerJson) => ServiceProvider.fromJson(
//           providerJson as Map<String, dynamic>))
//           .toList()
//           : [],
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       'serviceId': serviceId,
//       'categoryId': categoryId,
//       'name': name,
//       'description': description,
//       'price': price,
//       'imageUrl': imageUrl,
//       'duration': duration,
//       'createdAt': createdAt?.toIso8601String(),
//       'features': features,
//       'providers': providers.map((provider) => provider.toJson()).toList(),
//     };
//   }
// }
// class ServiceProvider {
//   final int? providerId;
//   final String name;
//   final String? phone;
//   final String? email;
//   final List<String> specialities;
//   final String? profileImage;
//   final double? rating;
//   final double? price;
//   final int? experience;
//   final int? reviews;
//   final int? serviceId;
//   final DateTime? createdAt;
//   double? averageRating; // Temporary field
//   int? reviewCount; // Temporary field
//
//   ServiceProvider({
//     this.providerId,
//     required this.name,
//     this.phone,
//     this.email,
//     required this.specialities,
//     this.profileImage,
//     this.rating,
//     this.price,
//     this.experience,
//     this.reviews,
//     this.serviceId,
//     this.createdAt,
//     this.averageRating,
//     this.reviewCount,
//   });
//
//   factory ServiceProvider.fromJson(Map<String, dynamic> json) {
//     return ServiceProvider(
//       providerId: json['providerId'],
//       name: json['name'],
//       phone: json['phone'],
//       email: json['email'],
//       specialities: json['specialities'] != null
//           ? List<String>.from(json['specialities'])
//           : [],
//       profileImage: json['profileImage'],
//       rating: json['rating']?.toDouble(),
//       price: json['price']?.toDouble(),
//       experience: json['experience'],
//       reviews: json['reviews'],
//       serviceId: json['serviceId'],
//       createdAt:
//       json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
//       averageRating: json['averageRating']?.toDouble(),
//       reviewCount: json['reviewCount'],
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       'providerId': providerId,
//       'name': name,
//       'phone': phone,
//       'email': email,
//       'specialities': specialities,
//       'profileImage': profileImage,
//       'rating': rating,
//       'price': price,
//       'experience': experience,
//       'reviews': reviews,
//       'serviceId': serviceId,
//       'createdAt': createdAt?.toIso8601String(),
//       'averageRating': averageRating,
//       'reviewCount': reviewCount,
//     };
//   }
// }
// class TaskPhoto {
//   final int? photoId;
//   final int bookingId;
//   final int providerId;
//   final String photoType;
//   final String photoUrl;
//   final DateTime? uploadedAt;
//
//   TaskPhoto({
//     this.photoId,
//     required this.bookingId,
//     required this.providerId,
//     required this.photoType,
//     required this.photoUrl,
//     this.uploadedAt,
//   });
//
//   factory TaskPhoto.fromJson(Map<String, dynamic> json) {
//     return TaskPhoto(
//       photoId: json['photoId'],
//       bookingId: json['bookingId'],
//       providerId: json['providerId'],
//       photoType: json['photoType'],
//       photoUrl: json['photoUrl'],
//       uploadedAt: json['uploadedAt'] != null
//           ? DateTime.parse(json['uploadedAt'])
//           : null,
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       'photoId': photoId,
//       'bookingId': bookingId,
//       'providerId': providerId,
//       'photoType': photoType,
//       'photoUrl': photoUrl,
//       'uploadedAt': uploadedAt?.toIso8601String(),
//     };
//   }
// }
// import 'Address.dart';
//
// class User {
//   final int? userId;
//   final String name;
//   final String email;
//   final String? phone;
//   final DateTime? createdAt;
//   final DateTime? updatedAt;
//   final String? imageUrl;
//   final List<Address> addresses;
//
//   User({
//     this.userId,
//     required this.name,
//     required this.email,
//     this.phone,
//     this.createdAt,
//     this.updatedAt,
//     this.imageUrl,
//     this.addresses = const [],
//   });
//
//   factory User.fromJson(Map<String, dynamic> json) {
//     var addressList = json['addresses'] as List<dynamic>?;
//     List<Address> addresses = addressList != null
//         ? addressList.map((address) => Address.fromJson(address)).toList()
//         : [];
//
//     return User(
//       userId: json['userId'] as int?,
//       name: json['name'] as String,
//       email: json['email'] as String,
//       phone: json['phone'] as String?,
//       createdAt: json['createdAt'] != null
//           ? DateTime.parse(json['createdAt'] as String)
//           : null,
//       updatedAt: json['updatedAt'] != null
//           ? DateTime.parse(json['updatedAt'] as String)
//           : null,
//       imageUrl: json['imageUrl'] as String?,
//       addresses: addresses,
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       'userId': userId,
//       'name': name,
//       'email': email,
//       'phone': phone,
//       'createdAt': createdAt?.toIso8601String(),
//       'updatedAt': updatedAt?.toIso8601String(),
//       'imageUrl': imageUrl,
//       'addresses': addresses.map((address) => address.toJson()).toList(),
//     };
//   }
// }
