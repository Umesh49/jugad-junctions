import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:jugad_junction/payments_and_orders/payment_failure.dart';
import 'package:jugad_junction/payments_and_orders/payment_success.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../components/premium_button.dart';
import '../components/premium_card.dart';
import '../config.dart';
import '../models/Service.dart';
import '../models/ServiceProvider.dart';
import '../theme/theme.dart';

class PaymentConfirmationPage extends StatefulWidget {
  final int serviceId;
  final int userId;
  final int providerId;
  final String date;
  final String time;

  const PaymentConfirmationPage({
    Key? key,
    required this.serviceId,
    required this.userId,
    required this.providerId,
    required this.date,
    required this.time,
  }) : super(key: key);

  @override
  _PaymentConfirmationPageState createState() =>
      _PaymentConfirmationPageState();
}

class _PaymentConfirmationPageState extends State<PaymentConfirmationPage> {
  late Future<Map<String, dynamic>> paymentDetailsFuture;
  late Razorpay _razorpay;
  int? _bookingId;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    paymentDetailsFuture = _fetchPaymentDetails();
    _initializeRazorpay();
  }

  void _initializeRazorpay() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text("External Wallet Selected: ${response.walletName}")),
    );
  }

  Future<Map<String, dynamic>> _fetchPaymentDetails() async {
    try {
      final serviceResponse = await http.get(
        Uri.parse('${Config.apiUrl}/services/${widget.serviceId}'),
      );
      final serviceData = json.decode(serviceResponse.body);
      final service = Service.fromJson(serviceData);

      final providerResponse = await http.get(
        Uri.parse('${Config.apiUrl}/service_providers/${widget.providerId}'),
      );
      final providerData = json.decode(providerResponse.body);
      final serviceProvider = ServiceProvider.fromJson(providerData);

      // Calculate payment breakdown
      final basePrice = serviceProvider.price;
      final travellingExp = 100;
      final platformCharge = basePrice! * 0.1;
      final otherCharges = 25.0;
      final totalAmount =
          basePrice + travellingExp + platformCharge + otherCharges;

      return {
        'service': service,
        'provider': serviceProvider,
        'paymentBreakdown': {
          'basePrice': basePrice,
          'travellingExp': travellingExp,
          'platformCharge': platformCharge,
          'otherCharges': otherCharges,
          'totalAmount': totalAmount,
        },
      };
    } catch (e) {
      print("Error: $e");
      throw Exception('Failed to load payment details');
    }
  }

  Future<void> _handlePaymentSuccess(PaymentSuccessResponse response) async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);

    try {
      final paymentDetails = await paymentDetailsFuture;

      final totalAmount = paymentDetails['paymentBreakdown']['totalAmount'];
      if (totalAmount == null || totalAmount <= 0) {
        throw Exception("Invalid payment amount");
      }

      // Create booking first
      final bookingData = await _createBooking(totalAmount);
      _bookingId = bookingData['id'];

      // Create payment record
      final paymentData =
          await _createPayment(totalAmount, response.paymentId!);

      // Navigate to success page
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => PaymentSuccessPage(
            userId: widget.userId,
            amount: totalAmount,
            bookingId: _bookingId!,
            paymentId: paymentData['paymentId'],
            serviceId: widget.serviceId,
            providerId: widget.providerId,
            paymentDate: DateTime.now().toIso8601String(),
            status: 'completed',
            paymentMethod: 'Razorpay',
            transactionId: response.paymentId!,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => PaymentFailurePage(
            userId: widget.userId,
            errorMessage:
                "Payment processed but booking failed: ${e.toString()}",
            paymentId: response.paymentId,
          ),
        ),
      );
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    final failureId = 'FAIL-${DateTime.now().millisecondsSinceEpoch}';
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentFailurePage(
          userId: widget.userId,
          errorMessage: response.message ?? 'Payment failed',
          isCancelled: response.code == Razorpay.PAYMENT_CANCELLED,
          paymentId: failureId, // Custom generated ID
        ),
      ),
    );
  }

  Future<Map<String, dynamic>> _createBooking(double totalAmount) async {
    final response = await http.post(
      Uri.parse('${Config.apiUrl}/bookings'),
      headers: {"Content-Type": "application/json"},
      body: json.encode({
        "userId": widget.userId,
        "serviceId": widget.serviceId,
        "providerId": widget.providerId,
        "bookingDate": widget.date,
        "bookingTime": widget.time,
        "status": "confirmed",
        "totalPrice": totalAmount,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to create booking: ${response.body}');
    }

    return json.decode(response.body);
  }

  Future<Map<String, dynamic>> _createPayment(
      double amount, String transactionId) async {
    final response = await http.post(
      Uri.parse('${Config.apiUrl}/payments'),
      headers: {"Content-Type": "application/json"},
      body: json.encode({
        "bookingId": _bookingId,
        "userId": widget.userId,
        "serviceId": widget.serviceId,
        "providerId": widget.providerId,
        "paymentDate": DateTime.now().toIso8601String(),
        "amount": amount,
        "status": "completed",
        "paymentMethod": "Razorpay",
        "transactionId": transactionId,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to create payment record: ${response.body}');
    }

    return json.decode(response.body);
  }

  void _startPayment(double amount) {
    final options = {
      'key': 'rzp_test_PaZObYgUzn4Dzw',
      'amount': (amount * 100).toInt(),
      'name': 'Jugad Junction',
      'description': 'Service Booking',
      'prefill': {'contact': '0000000000', 'email': 'test@example.com'},
      'external': {
        'wallets': ['paytm']
      }
    };
    try {
      _razorpay.open(options);
    } catch (e) {
      print("Error in _startPayment: $e");
      _showErrorDialog("An error occurred while initializing the payment: $e");
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Payment Error"),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              child: Text("OK"),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: AppTheme.primaryGradient),
        ),
        child: SafeArea(
          child: FutureBuilder<Map<String, dynamic>>(
            future: paymentDetailsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              } else if (!snapshot.hasData) {
                return Center(child: Text('No payment data available.'));
              }

              final paymentDetails = snapshot.data!;
              final service = paymentDetails['service'] as Service;
              final provider = paymentDetails['provider'] as ServiceProvider;
              final paymentBreakdown =
                  paymentDetails['paymentBreakdown'] as Map<String, dynamic>;

              return CustomScrollView(
                slivers: [
                  SliverAppBar(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.transparent,
                    title: Text(
                      'Payment Confirmation',
                    ),
                    floating: true,
                  ),
                  SliverFillRemaining(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppTheme.mediumSpacing),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildConfirmationMessage(),
                          const SizedBox(height: AppTheme.mediumSpacing),
                          _buildServiceDetails(service, provider),
                          const SizedBox(height: AppTheme.mediumSpacing),
                          _buildBookingDetails(),
                          const SizedBox(height: AppTheme.mediumSpacing),
                          _buildPaymentDetails(paymentBreakdown),
                          const SizedBox(height: AppTheme.largeSpacing),
                          PremiumButton(
                            text: 'Confirm and Pay',
                            onPressed: () =>
                                _startPayment(paymentBreakdown['totalAmount']),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildConfirmationMessage() {
    return Text(
      'Please confirm your booking details',
      style: AppTheme.textTheme.headlineSmall?.copyWith(
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildServiceDetails(Service service, ServiceProvider provider) {
    return PremiumCard(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.mediumSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Service Details',
              style: AppTheme.textTheme.titleLarge?.copyWith(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppTheme.smallSpacing),
            _buildDetailRow('Service ID', service.serviceId.toString()),
            _buildDetailRow('Service Name', service.name),
            const SizedBox(height: AppTheme.mediumSpacing),
            Text(
              'Provider Details',
              style: AppTheme.textTheme.titleMedium?.copyWith(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppTheme.smallSpacing),
            _buildDetailRow('Provider Name', provider.name),
            _buildDetailRow(
                'Rating',
                provider.averageRating != null
                    ? '${provider.averageRating} ★'
                    : 'No Rating'),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingDetails() {
    return PremiumCard(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.mediumSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Booking Details',
              style: AppTheme.textTheme.titleLarge?.copyWith(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppTheme.smallSpacing),
            _buildDetailRow('Date', widget.date),
            _buildDetailRow('Time', widget.time),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentDetails(Map<String, dynamic> paymentBreakdown) {
    return PremiumCard(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.mediumSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Payment Details',
              style: AppTheme.textTheme.titleLarge?.copyWith(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppTheme.smallSpacing),
            _buildPaymentRow(
                'Base Price', paymentBreakdown['basePrice']?.toDouble() ?? 0.0),
            _buildPaymentRow('Travelling Expenses',
                paymentBreakdown['travellingExp']?.toDouble() ?? 0.0),
            _buildPaymentRow('Platform Charge',
                paymentBreakdown['platformCharge']?.toDouble() ?? 0.0),
            _buildPaymentRow('Other Charges',
                paymentBreakdown['otherCharges']?.toDouble() ?? 0.0),
            const Divider(color: Colors.black26, thickness: 1),
            _buildPaymentRow('Total Amount',
                paymentBreakdown['totalAmount']?.toDouble() ?? 0.0,
                isBold: true),
          ],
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

  Widget _buildPaymentRow(String label, double amount, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTheme.textTheme.bodyMedium?.copyWith(
              color: Colors.black54,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            '₹${amount.toStringAsFixed(2)}',
            style: AppTheme.textTheme.bodyMedium?.copyWith(
              color: Colors.black87,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
