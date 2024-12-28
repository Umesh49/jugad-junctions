import 'package:intl/intl.dart';

class Payment {
  final int? paymentId;
  final int? bookingId;
  final int? userId;
  final DateTime? paymentDate; // Nullable date in case it's missing
  final double amount;
  final String status;
  final String paymentMethod;
  final int? serviceId;
  final int? providerId;

  Payment({
    this.paymentId,
    required this.bookingId,
    required this.userId,
    this.paymentDate,
    required this.amount,
    required this.status,
    required this.paymentMethod,
    this.serviceId,
    this.providerId,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    print('Parsing Payment JSON: $json');
    return Payment(
      paymentId: json['paymentId'] != null
          ? int.tryParse(json['paymentId'].toString())
          : null,
      bookingId: json['bookingId'] != null
          ? int.tryParse(json['bookingId'].toString())
          : null,
      userId: json['userId'] != null
          ? int.tryParse(json['userId'].toString())
          : null,
      paymentDate: _parseDate(json['paymentDate']),
      amount: (json['amount'] ?? 0.0).toDouble(),
      status: json['status'] ?? '',
      paymentMethod: json['paymentMethod'] ?? '',
      serviceId: json['serviceId'] != null
          ? int.tryParse(json['serviceId'].toString())
          : null,
      providerId: json['providerId'] != null
          ? int.tryParse(json['providerId'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'paymentId': paymentId,
      'bookingId': bookingId,
      'userId': userId,
      'paymentDate': paymentDate?.toIso8601String(), // Handling nullable date
      'amount': amount,
      'status': status,
      'paymentMethod': paymentMethod,
      'serviceId': serviceId,
      'providerId': providerId,
    };
  }

  // Parse a nullable date string
  static DateTime? _parseDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return null;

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

  // Get formatted date for display
  String get formattedDate {
    if (paymentDate == null) return 'N/A';
    final DateFormat dateFormat = DateFormat('yyyy-MM-dd');
    return dateFormat.format(paymentDate!);
  }

  // Get formatted time for display
  String get formattedTime {
    if (paymentDate == null) return 'N/A';
    final DateFormat timeFormat = DateFormat('HH:mm');
    return timeFormat.format(paymentDate!);
  }
}
