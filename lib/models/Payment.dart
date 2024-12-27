import 'package:intl/intl.dart';

class Payment {
  final int? paymentId;
  final int? bookingId;
  final int? userId;
  final DateTime paymentDate;
  final double amount;
  final String status;
  final String paymentMethod;
  final int? serviceId;
  final int? providerId;

  Payment({
    this.paymentId,
    required this.bookingId,
    required this.userId,
    required this.paymentDate,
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
      'paymentDate': paymentDate.toIso8601String(),
      'amount': amount,
      'status': status,
      'paymentMethod': paymentMethod,
      'serviceId': serviceId,
      'providerId': providerId,
    };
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
