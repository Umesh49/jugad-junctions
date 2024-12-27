import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../config.dart';
import '../models/Booking.dart';
import '../models/Payment.dart';
import '../models/ServiceProvider.dart';
import '../theme/theme.dart';

class BookingDetailsPage extends StatefulWidget {
  final String bookingId;
  final int userId;

  const BookingDetailsPage({
    Key? key,
    required this.bookingId,
    required this.userId,
  }) : super(key: key);

  @override
  _BookingDetailsPageState createState() => _BookingDetailsPageState();
}

class _BookingDetailsPageState extends State<BookingDetailsPage> {
  late Future<Map<String, dynamic>> _bookingData;

  @override
  void initState() {
    super.initState();
    _bookingData = _fetchAllDetails();
  }

  Future<Map<String, dynamic>> _fetchAllDetails() async {
    try {
      // Fetch booking details first
      final bookingResponse =
          await fetchBookingDetails(widget.bookingId, widget.userId);

      // Fetch payment details after booking details
      final paymentResponse =
          await fetchPaymentDetails(widget.bookingId, widget.userId);

      // Fetch provider details after payment details
      final providerResponse =
          await fetchProviderDetails(widget.bookingId, widget.userId);

      return {
        'booking': bookingResponse,
        'payment': paymentResponse,
        'provider': providerResponse,
      };
    } catch (e) {
      throw Exception('Failed to load booking details: $e');
    }
  }

  Future<Booking> fetchBookingDetails(String bookingId, int userId) async {
    final response = await http.get(
      Uri.parse('${Config.apiUrl}/bookings/$bookingId?userId=$userId'),
    );

    if (response.statusCode == 200) {
      return Booking.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load booking details');
    }
  }

  Future<Payment> fetchPaymentDetails(String bookingId, int userId) async {
    final response = await http.get(
      Uri.parse(
          '${Config.apiUrl}/payments?bookingId=$bookingId&userId=$userId'),
    );

    if (response.statusCode == 200) {
      return Payment.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load payment details');
    }
  }

  Future<ServiceProvider> fetchProviderDetails(
      String bookingId, int userId) async {
    final response = await http.get(
      Uri.parse(
          '${Config.apiUrl}/service_providers/booking/$bookingId?userId=$userId'),
    );

    if (response.statusCode == 200) {
      return ServiceProvider.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load provider details');
    }
  }

  Widget _buildStatusBadge(String status) {
    Color backgroundColor;
    Color textColor;

    switch (status.toLowerCase()) {
      case 'confirmed':
        backgroundColor = Colors.green.shade100;
        textColor = Colors.green.shade800;
        break;
      case 'pending':
        backgroundColor = Colors.orange.shade100;
        textColor = Colors.orange.shade800;
        break;
      case 'cancelled':
        backgroundColor = Colors.red.shade100;
        textColor = Colors.red.shade800;
        break;
      case 'completed':
        backgroundColor = Colors.blue.shade100;
        textColor = Colors.blue.shade800;
        break;
      default:
        backgroundColor = Colors.grey.shade100;
        textColor = Colors.grey.shade800;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildDetailSection({
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: AppTheme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem({
    required String label,
    required String value,
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20, color: Colors.grey),
            const SizedBox(width: 8),
          ],
          Text(
            '$label: ',
            style: AppTheme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTheme.textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            Text('Booking Details', style: AppTheme.textTheme.headlineMedium),
        backgroundColor: AppTheme.primaryColor,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _bookingData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 48, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(
                      'Error loading booking details',
                      style: AppTheme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                      style: AppTheme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: Text('No booking data available'));
          }

          final booking = snapshot.data!['booking'] as Booking;
          final payment = snapshot.data!['payment'] as Payment;
          final provider = snapshot.data!['provider'] as ServiceProvider;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Booking Summary
                _buildDetailSection(
                  title: 'Booking Summary',
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Booking #${booking.bookingId}',
                          style: AppTheme.textTheme.titleLarge,
                        ),
                        _buildStatusBadge(booking.status),
                      ],
                    ),
                    const Divider(height: 24),
                    _buildDetailItem(
                      label: 'Service',
                      value: booking.serviceName,
                      icon: Icons.cleaning_services,
                    ),
                    _buildDetailItem(
                      label: 'Date',
                      value: booking.formattedDate,
                      icon: Icons.calendar_today,
                    ),
                    _buildDetailItem(
                      label: 'Time',
                      value: booking.formattedTime,
                      icon: Icons.access_time,
                    ),
                    _buildDetailItem(
                      label: 'Total Amount',
                      value: '\$${booking.totalPrice.toStringAsFixed(2)}',
                      icon: Icons.attach_money,
                    ),
                  ],
                ),

                // Payment Details
                _buildDetailSection(
                  title: 'Payment Information',
                  children: [
                    _buildDetailItem(
                      label: 'Payment Method',
                      value: payment.paymentMethod,
                      icon: Icons.payment,
                    ),
                    _buildDetailItem(
                      label: 'Payment Status',
                      value: payment.status,
                      icon: Icons.info_outline,
                    ),
                    _buildDetailItem(
                      label: 'Payment Date',
                      value: DateFormat('MMM dd, yyyy HH:mm')
                          .format(payment.paymentDate),
                      icon: Icons.event,
                    ),
                  ],
                ),

                // Service Provider Details
                _buildDetailSection(
                  title: 'Service Provider',
                  children: [
                    _buildDetailItem(
                      label: 'Name',
                      value: provider.name,
                      icon: Icons.person,
                    ),
                    _buildDetailItem(
                      label: 'Phone',
                      value: provider.phone ?? 'N/A',
                      icon: Icons.phone,
                    ),
                    _buildDetailItem(
                      label: 'Email',
                      value: provider.email ?? 'N/A',
                      icon: Icons.email,
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
