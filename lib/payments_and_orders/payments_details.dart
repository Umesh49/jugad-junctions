import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:jugad_junction/config.dart';
import 'package:jugad_junction/models/payment.dart';
import 'package:jugad_junction/theme/theme.dart';

class PaymentDetailsPage extends StatefulWidget {
  final int paymentId;
  final int userId;

  const PaymentDetailsPage({
    Key? key,
    required this.paymentId,
    required this.userId,
  }) : super(key: key);

  @override
  _PaymentDetailsPageState createState() => _PaymentDetailsPageState();
}

class _PaymentDetailsPageState extends State<PaymentDetailsPage> {
  late Future<Payment> _paymentDetailsFuture;

  @override
  void initState() {
    super.initState();
    _paymentDetailsFuture =
        fetchPaymentDetails(widget.userId, widget.paymentId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: FutureBuilder<Payment>(
          future: _paymentDetailsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _buildLoadingState();
            } else if (snapshot.hasError) {
              return _buildErrorState(snapshot.error);
            } else if (snapshot.hasData) {
              return _buildPaymentDetails(snapshot.data!);
            }
            return _buildEmptyState();
          },
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
      ),
    );
  }

  Widget _buildErrorState(Object? error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 48, color: AppTheme.errorColor),
          SizedBox(height: AppTheme.mediumSpacing),
          Text(
            'Oops! Something went wrong.',
            style: AppTheme.textTheme.titleLarge
                ?.copyWith(color: AppTheme.errorColor),
          ),
          SizedBox(height: AppTheme.smallSpacing),
          Text(
            error.toString(),
            style: AppTheme.textTheme.bodyMedium
                ?.copyWith(color: AppTheme.textColorLight),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: AppTheme.mediumSpacing),
          ElevatedButton.icon(
            onPressed: () {
              setState(() {
                _paymentDetailsFuture =
                    fetchPaymentDetails(widget.userId, widget.paymentId);
              });
            },
            icon: Icon(Icons.refresh),
            label: Text('Retry'),
            style: ElevatedButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: AppTheme.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Text(
        'No payment details found.',
        style: AppTheme.textTheme.titleLarge
            ?.copyWith(color: AppTheme.textColorLight),
      ),
    );
  }

  Widget _buildPaymentDetails(Payment payment) {
    return CustomScrollView(
      slivers: [
        _buildAppBar(payment),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.mediumSpacing),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPaymentOverview(payment),
                SizedBox(height: AppTheme.mediumSpacing),
                _buildPaymentInfo(payment),
                SizedBox(height: AppTheme.mediumSpacing),
                _buildAdditionalInfo(payment),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAppBar(Payment payment) {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        title: Text('',
            style:
                AppTheme.textTheme.titleLarge?.copyWith(color: Colors.white)),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: AppTheme.primaryGradient,
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '₹${payment.amount.toStringAsFixed(2)}',
                  style: AppTheme.textTheme.displaySmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: AppTheme.smallSpacing),
                _buildStatusChip(payment.status),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.toUpperCase(),
        style: AppTheme.textTheme.labelLarge?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildPaymentOverview(Payment payment) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.mediumBorderRadius)),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.mediumSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Payment Overview', style: AppTheme.textTheme.titleLarge),
            SizedBox(height: AppTheme.smallSpacing),
            _buildInfoRow(Icons.confirmation_number, 'Payment ID',
                payment.paymentId.toString()),
            _buildInfoRow(Icons.calendar_today, 'Date',
                _formatDate(payment.paymentDate!)),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentInfo(Payment payment) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.mediumBorderRadius)),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.mediumSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Payment Information', style: AppTheme.textTheme.titleLarge),
            SizedBox(height: AppTheme.smallSpacing),
            _buildInfoRow(Icons.payment, 'Method', payment.paymentMethod),
            _buildInfoRow(Icons.account_balance_wallet, 'Amount',
                '₹${payment.amount.toStringAsFixed(2)}'),
            _buildInfoRow(Icons.info_outline, 'Status', payment.status),
          ],
        ),
      ),
    );
  }

  Widget _buildAdditionalInfo(Payment payment) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.mediumBorderRadius)),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.mediumSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Additional Information',
                style: AppTheme.textTheme.titleLarge),
            SizedBox(height: AppTheme.smallSpacing),
            _buildInfoRow(
                Icons.bookmark, 'Booking ID', payment.bookingId.toString()),
            _buildInfoRow(
                Icons.build, 'Service ID', payment.serviceId.toString()),
            _buildInfoRow(
                Icons.person, 'Provider ID', payment.providerId.toString()),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.smallSpacing / 2),
      child: Row(
        children: [
          Icon(icon,
              color: AppTheme.primaryColor, size: AppTheme.mediumIconSize),
          SizedBox(width: AppTheme.smallSpacing),
          Expanded(
            child: Text(label,
                style: AppTheme.textTheme.bodyMedium
                    ?.copyWith(color: AppTheme.textColorLight)),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTheme.textTheme.bodyLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return AppTheme.successColor;
      case 'pending':
        return AppTheme.warningColor;
      case 'failed':
        return AppTheme.errorColor;
      default:
        return AppTheme.greyColor;
    }
  }

  String _formatDate(DateTime dateTime) {
    return DateFormat('MMM dd, yyyy').format(dateTime);
  }

  String _formatTime(DateTime dateTime) {
    return DateFormat('hh:mm a').format(dateTime);
  }

  Future<Payment> fetchPaymentDetails(int userId, int paymentId) async {
    final response = await http
        .get(Uri.parse('${Config.apiUrl}/payments/$paymentId?userId=$userId'));
    if (response.statusCode == 200) {
      return Payment.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load payment details');
    }
  }
}
