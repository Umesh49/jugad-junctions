import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../components/premium_button.dart';
import '../components/premium_card.dart';
import '../config.dart';
import '../models/Service.dart';
import '../models/ServiceProvider.dart';
import '../models/User.dart';
import '../theme/theme.dart';
import 'payment_failure.dart';
import 'payment_success.dart';

class PaymentConfirmationPage extends StatefulWidget {
  final int serviceId;
  final int userId;
  final int providerId;
  final String date;
  final String time;
  final int scheduleId;
  final int addressId;

  const PaymentConfirmationPage({
    Key? key,
    required this.serviceId,
    required this.userId,
    required this.providerId,
    required this.date,
    required this.time,
    required this.scheduleId,
    required this.addressId,
  }) : super(key: key);

  @override
  _PaymentConfirmationPageState createState() =>
      _PaymentConfirmationPageState();
}

class _PaymentConfirmationPageState extends State<PaymentConfirmationPage> {
  late Future<Map<String, dynamic>> paymentDetailsFuture;
  late Razorpay _razorpay;
  bool _isProcessing = false;
  int? _bookingId;
  late Future<User> userDetails;

  @override
  void initState() {
    super.initState();
    paymentDetailsFuture = _fetchPaymentDetails();
    _initializeRazorpay();
    userDetails = _fetchUserDetails(widget.userId);
  }

  void _initializeRazorpay() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  Future<Map<String, dynamic>> _fetchPaymentDetails() async {
    try {
      final service = await _fetchService(widget.serviceId);
      final provider = await _fetchProvider(widget.providerId);
      final travellingExp = 100.0;
      final platformCharge = (provider.price ?? 0.0) * 0.1;
      final otherCharges = 25.0;
      final totalAmount =
          provider.price! + travellingExp + platformCharge + otherCharges;

      return {
        'service': service,
        'provider': provider,
        'paymentBreakdown': {
          'basePrice': provider.price,
          'travellingExp': travellingExp,
          'platformCharge': platformCharge,
          'otherCharges': otherCharges,
          'totalAmount': totalAmount,
        },
      };
    } catch (e) {
      debugPrint('Error fetching payment details: $e');
      throw Exception('Error fetching payment details');
    }
  }

  Future<Service> _fetchService(int serviceId) async {
    final response =
        await http.get(Uri.parse('${Config.apiUrl}/services/$serviceId'));

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch service details');
    }

    // Parse the response body and return the Service model
    final data = json.decode(response.body);
    return Service.fromJson(data['data']);
  }

  Future<ServiceProvider> _fetchProvider(int providerId) async {
    final response = await http
        .get(Uri.parse('${Config.apiUrl}/service_providers/$providerId'));
    if (response.statusCode != 200)
      throw Exception('Failed to fetch provider details');
    return ServiceProvider.fromJson(json.decode(response.body));
  }

  Future<User> _fetchUserDetails(int userId) async {
    final response =
        await http.get(Uri.parse('${Config.apiUrl}/users/$userId'));
    if (response.statusCode != 200)
      throw Exception('Failed to fetch user details');
    return User.fromJson(json.decode(response.body));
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

    if (response.statusCode != 201) throw Exception('Failed to create booking');
    final bookingData = json.decode(response.body);
    return {'id': bookingData['id'] ?? 0};
  }

  Future<Map<String, dynamic>> _createPayment(
      double amount, String transactionId) async {
    final response = await http.post(
      Uri.parse('${Config.apiUrl}/payments'),
      headers: {"Content-Type": "application/json"},
      body: json.encode({
        "bookingId": _bookingId ?? 0,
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

    if (response.statusCode != 201)
      throw Exception('Failed to create payment record');
    final paymentData = json.decode(response.body);
    return {'paymentId': paymentData['paymentId'] ?? 0};
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    if (_isProcessing) return;
    setState(() {
      _isProcessing = true;
    });

    try {
      final paymentDetails = await paymentDetailsFuture;
      final totalAmount = paymentDetails['paymentBreakdown']['totalAmount'];
      final bookingData = await _createBooking(totalAmount);
      _bookingId = bookingData['id'];

      final paymentData =
          await _createPayment(totalAmount, response.paymentId!);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => PaymentSuccessPage(
            userId: widget.userId,
            amount: totalAmount,
            bookingId: _bookingId ?? 0,
            paymentId: paymentData['paymentId'] ?? 0,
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
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => PaymentFailurePage(
              userId: widget.userId, errorMessage: 'Payment failed: $e'),
        ),
      );
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentFailurePage(
          userId: widget.userId,
          errorMessage: response.message ?? 'Payment error',
        ),
      ),
    );
  }

  void _startPayment(double amount) {
    final options = {
      'key': 'rzp_test_PaZObYgUzn4Dzw',
      'amount': (amount * 100).toInt(),
      'name': 'Jugad Junction',
      'description': 'Service Booking Payment',
      'prefill': {
        'contact': '0000000000',
        'email': 'accounts@jugad-junction.com',
      },
    };
    _razorpay.open(options);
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
                    title: Text('Payment Confirmation'),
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
                          const SizedBox(height: AppTheme.mediumSpacing),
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
            const SizedBox(height: AppTheme.smallSpacing),
            FutureBuilder<User>(
              future: userDetails,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting)
                  return CircularProgressIndicator();
                if (snapshot.hasError) return Text('Error: ${snapshot.error}');
                final user = snapshot.data!;
                return _buildDetailRow('User Name', user.name);
              },
            ),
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
              'Payment Breakdown',
              style: AppTheme.textTheme.titleLarge?.copyWith(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppTheme.smallSpacing),
            _buildDetailRow('Base Price', '\$${paymentBreakdown['basePrice']}'),
            _buildDetailRow(
                'Travelling Exp', '\$${paymentBreakdown['travellingExp']}'),
            _buildDetailRow(
                'Platform Charge', '\$${paymentBreakdown['platformCharge']}'),
            _buildDetailRow(
                'Other Charges', '\$${paymentBreakdown['otherCharges']}'),
            const SizedBox(height: AppTheme.smallSpacing),
            _buildDetailRow(
                'Total Amount', '\$${paymentBreakdown['totalAmount']}'),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTheme.textTheme.bodyMedium?.copyWith(color: Colors.black),
        ),
        Text(
          value,
          style: AppTheme.textTheme.bodyMedium?.copyWith(color: Colors.black),
        ),
      ],
    );
  }
}
