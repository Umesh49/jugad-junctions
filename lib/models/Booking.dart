import 'package:intl/intl.dart';

class Booking {
  final int bookingId;
  final int userId;
  final int serviceId;
  final int providerId;
  final DateTime bookingDate;
  final String status;
  final double totalPrice;
  final String serviceName;
  final String providerName;
  final String paymentMethod;
  final String paymentStatus;
  final String? serviceDescription;
  final int? serviceDuration;
  final double? servicePrice;
  final DateTime? createdAt;

  late final String formattedDate;
  late final String formattedTime;

  Booking({
    required this.bookingId,
    required this.userId,
    required this.serviceId,
    required this.providerId,
    required this.bookingDate,
    required this.status,
    required this.totalPrice,
    required this.serviceName,
    required this.providerName,
    required this.paymentMethod,
    required this.paymentStatus,
    this.serviceDescription,
    this.serviceDuration,
    this.servicePrice,
    this.createdAt,
  }) {
    formattedDate = DateFormat('yyyy-MM-dd').format(bookingDate);
    formattedTime = DateFormat('hh:mm a').format(bookingDate);
  }

  factory Booking.fromJson(Map<String, dynamic> json) {
    try {
      final bookingData = json['bookingDetails'] ?? json;
      final serviceData = json['service'] ?? json;

      return Booking(
        bookingId: bookingData['bookingId'] ?? 0,
        userId: bookingData['userId'] ?? 0,
        serviceId: serviceData['serviceId'] ?? bookingData['serviceId'] ?? 0,
        providerId: bookingData['providerId'] ?? 0,
        bookingDate: _parseDate(bookingData['bookingDate']),
        status: bookingData['status'] ?? '',
        totalPrice: (bookingData['totalPrice'] is int)
            ? (bookingData['totalPrice'] as int).toDouble()
            : (bookingData['totalPrice'] ?? 0.0).toDouble(),
        serviceName: serviceData['name'] ?? bookingData['serviceName'] ?? '',
        providerName: json['providerName'] ?? '',
        paymentMethod: json['paymentMethod'] ?? '',
        paymentStatus: json['paymentStatus'] ?? '',
        serviceDescription: serviceData['description'],
        serviceDuration: serviceData['duration'],
        servicePrice: serviceData['price']?.toDouble(),
        createdAt: bookingData['createdAt'] != null
            ? _parseDate(bookingData['createdAt'])
            : null,
      );
    } catch (e) {
      print('Error parsing Booking: $e');
      rethrow;
    }
  }

  static DateTime _parseDate(String dateStr) {
    final List<DateFormat> formatters = [
      DateFormat("yyyy-MM-dd'T'HH:mm:ss"),
      DateFormat("yyyy-MM-dd HH:mm:ss"),
      DateFormat("yyyy-MM-dd h:mm a"),
      DateFormat("yyyy-MM-dd"),
    ];

    for (final formatter in formatters) {
      try {
        return formatter.parse(dateStr);
      } catch (_) {
        continue;
      }
    }
    throw FormatException('Invalid date format: $dateStr');
  }

  Map<String, dynamic> toJson() => {
        'bookingId': bookingId,
        'userId': userId,
        'serviceId': serviceId,
        'providerId': providerId,
        'bookingDate': bookingDate.toIso8601String(),
        'status': status,
        'totalPrice': totalPrice,
        'serviceName': serviceName,
        'providerName': providerName,
        'paymentMethod': paymentMethod,
        'paymentStatus': paymentStatus,
        'serviceDescription': serviceDescription,
        'serviceDuration': serviceDuration,
        'servicePrice': servicePrice,
        'createdAt': createdAt?.toIso8601String(),
      };
}
