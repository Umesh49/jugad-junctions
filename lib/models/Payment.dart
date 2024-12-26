class Payment {
  final int paymentId;
  final int bookingId;
  final int userId;
  final String paymentDate;
  final double amount;
  final String status;
  final String paymentMethod;

  Payment({
    required this.paymentId,
    required this.bookingId,
    required this.userId,
    required this.paymentDate,
    required this.amount,
    required this.status,
    required this.paymentMethod,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      paymentId: json['paymentId'],
      bookingId: json['bookingId'],
      userId: json['userId'],
      paymentDate: json['paymentDate'] ?? '',
      amount: json['amount'],
      status: json['status'],
      paymentMethod: json['paymentMethod'] ?? '',
    );
  }

  // Add copyWith to update the amount
  Payment copyWith({double? amount}) {
    return Payment(
      paymentId: this.paymentId,
      bookingId: this.bookingId,
      userId: this.userId,
      paymentDate: this.paymentDate,
      amount: amount ?? this.amount,
      status: this.status,
      paymentMethod: this.paymentMethod,
    );
  }
}
