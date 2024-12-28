import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:jugad_junction/config.dart';
import 'package:jugad_junction/models/payment.dart';
import 'package:jugad_junction/payments_and_orders/payments_details.dart';
import 'package:jugad_junction/theme/theme.dart';

class PaymentsPage extends StatefulWidget {
  final int userId;

  const PaymentsPage({Key? key, required this.userId}) : super(key: key);

  @override
  State<PaymentsPage> createState() => _PaymentsPageState();
}

class _PaymentsPageState extends State<PaymentsPage> {
  Future<List<Payment>>? _futurePayments;

  @override
  void initState() {
    super.initState();
    _futurePayments = fetchPayments(widget.userId);
  }

  Future<List<Payment>> fetchPayments(int userId) async {
    final response =
        await http.get(Uri.parse('${Config.apiUrl}/payments?userId=$userId'));

    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      return data.map((json) => Payment.fromJson(json)).toList();
    } else {
      throw Exception('Failed to fetch payments');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryColor,
        title: Text(
          'Payments',
        ),
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {
            _futurePayments = fetchPayments(widget.userId);
          });
        },
        child: FutureBuilder<List<Payment>>(
          future: _futurePayments,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  valueColor:
                      AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                ),
              );
            } else if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Error: ${snapshot.error}',
                      style: AppTheme.textTheme.bodyLarge
                          ?.copyWith(color: AppTheme.errorColor),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppTheme.mediumSpacing),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _futurePayments = fetchPayments(widget.userId);
                        });
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            } else if (snapshot.hasData) {
              final payments = snapshot.data!;
              if (payments.isEmpty) {
                return Center(
                  child: Text(
                    'No payments found.',
                    style: AppTheme.textTheme.bodyLarge
                        ?.copyWith(color: AppTheme.textColorLight),
                  ),
                );
              } else {
                return _buildPaymentList(payments);
              }
            } else {
              return const Center(child: Text('Something went wrong.'));
            }
          },
        ),
      ),
    );
  }

  Widget _buildPaymentList(List<Payment> payments) {
    return ListView.builder(
      padding: const EdgeInsets.all(AppTheme.mediumSpacing),
      itemCount: payments.length,
      itemBuilder: (context, index) {
        return _buildPaymentCard(payments[index]);
      },
    );
  }

  Widget _buildPaymentCard(Payment payment) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.mediumSpacing),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.mediumBorderRadius),
      ),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PaymentDetailsPage(
                paymentId: payment.paymentId!,
                userId: widget.userId,
              ),
            ),
          );
        },
        child: ListTile(
          contentPadding: const EdgeInsets.all(AppTheme.mediumSpacing),
          title: Text(
            'Payment ID: ${payment.paymentId}',
            style: AppTheme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppTheme.smallSpacing),
              Text(
                'Amount: ₹${payment.amount.toStringAsFixed(2)}',
                style: AppTheme.textTheme.bodyLarge
                    ?.copyWith(color: AppTheme.textColorLight),
              ),
              const SizedBox(height: AppTheme.smallSpacing / 2),
              Text(
                'Status: ${payment.status}',
                style: AppTheme.textTheme.bodyMedium?.copyWith(
                  color: _getStatusColor(payment.status),
                ),
              ),
              const SizedBox(height: AppTheme.smallSpacing / 2),
              Text(
                'Date: ${_formatDate(payment.paymentDate!)}',
                style: AppTheme.textTheme.bodySmall
                    ?.copyWith(color: AppTheme.textColorLight),
              ),
            ],
          ),
          trailing: Icon(Icons.arrow_forward_ios, color: AppTheme.primaryColor),
        ),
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
        return AppTheme.textColorLight;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
