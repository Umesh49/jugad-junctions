// payment_success_page.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // For date formatting

import '../bottom_nav_bar.dart';
import '../components/premium_button.dart';
import '../components/premium_card.dart';
import '../theme/theme.dart';

class PaymentSuccessPage extends StatelessWidget {
  final int userId;
  final double amount;
  final int bookingId;
  final int paymentId;
  final int serviceId;
  final int providerId;
  final String paymentDate;
  final String status;
  final String paymentMethod;
  final String? transactionId;

  const PaymentSuccessPage({
    Key? key,
    required this.userId,
    required this.amount,
    required this.bookingId,
    required this.paymentId,
    required this.serviceId,
    required this.providerId,
    required this.paymentDate,
    required this.status,
    required this.paymentMethod,
    this.transactionId,
  }) : super(key: key);

  String _formatDate(String date) {
    final parsedDate = DateTime.tryParse(date);
    return parsedDate != null
        ? DateFormat('yyyy-MM-dd').format(parsedDate)
        : date;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.green.shade100, Colors.green.shade200],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppTheme.mediumSpacing),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment:
                    CrossAxisAlignment.center, // Center align texts
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 100,
                    color: Colors.green,
                  ),
                  SizedBox(height: AppTheme.mediumSpacing),
                  Text(
                    'Payment Successful!',
                    style: AppTheme.textTheme.headlineMedium?.copyWith(
                      color: Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: AppTheme.smallSpacing),
                  Text(
                    'Thank you for your payment of ₹${amount.toStringAsFixed(2)}',
                    style: AppTheme.textTheme.titleMedium?.copyWith(
                      color: Colors.black54,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (transactionId != null) ...[
                    SizedBox(height: AppTheme.smallSpacing),
                    Text(
                      'Transaction ID: $transactionId',
                      style: AppTheme.textTheme.bodyMedium?.copyWith(
                        color: Colors.black54,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  SizedBox(height: AppTheme.largeSpacing),
                  PremiumCard(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.mediumSpacing),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment
                            .start, // Left-align the labels and values
                        children: [
                          Text(
                            'Booking Confirmation',
                            style: AppTheme.textTheme.titleLarge?.copyWith(
                              color: Colors.black87,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: AppTheme.mediumSpacing),
                          _buildDetailRow('Booking ID', bookingId.toString()),
                          _buildDetailRow('Payment ID', paymentId.toString()),
                          _buildDetailRow('Service ID', serviceId.toString()),
                          _buildDetailRow('Provider ID', providerId.toString()),
                          _buildDetailRow(
                              'Payment Date', _formatDate(paymentDate)),
                          _buildDetailRow('Status', status),
                          _buildDetailRow('Payment Method', paymentMethod),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: AppTheme.largeSpacing),
                  PremiumButton(
                    text: 'Return to Home',
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BottomNavBar(userId: userId),
                        ),
                        (route) => false,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTheme.textTheme.bodyMedium?.copyWith(
              color: Colors.black54,
            ),
          ),
          Text(
            value,
            style: AppTheme.textTheme.bodyMedium?.copyWith(
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
