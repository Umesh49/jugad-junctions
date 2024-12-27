import 'package:intl/intl.dart';

class Booking {
  final int? bookingId;
  final int userId;
  final int serviceId;
  final int providerId;
  final DateTime bookingDate;
  final String status;
  final double totalPrice;
  final String serviceName;
  final String providerName;
  final String? paymentMethod;
  final String? paymentStatus;
  final String? serviceDescription;
  final int? serviceDuration;
  final double? servicePrice;
  final DateTime? createdAt;
  final String? transactionId;

  late final String formattedDate;
  late final String formattedTime;

  Booking({
    this.bookingId,
    required this.userId,
    required this.serviceId,
    required this.providerId,
    required this.bookingDate,
    required this.status,
    required this.totalPrice,
    required this.serviceName,
    required this.providerName,
    this.paymentMethod,
    this.paymentStatus,
    this.serviceDescription,
    this.serviceDuration,
    this.servicePrice,
    this.createdAt,
    this.transactionId,
  }) {
    formattedDate = DateFormat('yyyy-MM-dd').format(bookingDate);
    formattedTime = DateFormat('hh:mm a').format(bookingDate);
  }

  factory Booking.fromJson(Map<String, dynamic> json) {
    print('Parsing Booking JSON: $json');
    try {
      final bookingData = json['bookingDetails'] ?? json;
      final serviceData = json['service'] ?? json;

      return Booking(
        bookingId: bookingData['bookingId'] != null
            ? int.tryParse(bookingData['bookingId'].toString())
            : null,
        userId: int.tryParse(bookingData['userId'].toString()) ?? 0,
        serviceId: int.tryParse(serviceData['serviceId']?.toString() ??
                bookingData['serviceId']?.toString() ??
                '0') ??
            0,
        providerId:
            int.tryParse(bookingData['providerId']?.toString() ?? '0') ?? 0,
        bookingDate: _parseDate(bookingData['bookingDate']),
        status: bookingData['status'] ?? '',
        totalPrice: (bookingData['totalPrice'] ?? 0.0).toDouble(),
        serviceName: serviceData['name'] ?? bookingData['serviceName'] ?? '',
        providerName: json['providerName'] ?? '',
        paymentMethod: json['paymentMethod'],
        paymentStatus: json['paymentStatus'],
        serviceDescription: serviceData['description'],
        serviceDuration:
            int.tryParse(serviceData['duration']?.toString() ?? ''),
        servicePrice: (serviceData['price'] ?? 0.0).toDouble(),
        createdAt: bookingData['createdAt'] != null
            ? _parseDate(bookingData['createdAt'])
            : null,
        transactionId: json['transactionId'],
      );
    } catch (e, stackTrace) {
      print('Error parsing Booking: $e\n$stackTrace');
      rethrow;
    }
  }

  static DateTime _parseDate(String? dateStr) {
    if (dateStr == null) throw FormatException('Date string is null');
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
}
