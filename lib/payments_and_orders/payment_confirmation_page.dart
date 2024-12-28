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

  Future<void> _handlePaymentSuccess(PaymentSuccessResponse response) async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);

    try {
      // Get and validate payment details
      print('Fetching payment details...');
      final paymentDetails = await paymentDetailsFuture;
      print('Payment details fetched: $paymentDetails');
      final paymentBreakdown = paymentDetails['paymentBreakdown'] ?? {};
      final totalAmount = paymentBreakdown['totalAmount'] ?? 0.0;
      print('Total amount: $totalAmount');

      // Validate widget parameters with null checks
      print('Validating widget parameters...');
      if (widget.userId == 0 ||
          widget.serviceId == 0 ||
          widget.providerId == 0 ||
          widget.date.isEmpty ||
          widget.time.isEmpty ||
          widget.addressId == 0 ||
          widget.scheduleId == 0) {
        throw Exception('Invalid data in widget parameters');
      }
      print('Widget parameters valid.');

      // Create booking with null checks
      print('Creating booking...');
      final bookingData = await _createBooking(totalAmount);
      print('Booking data: $bookingData');
      if (bookingData == null || bookingData['bookingId'] == null) {
        throw Exception('Failed to create booking');
      }

      _bookingId = bookingData['bookingId'] is String
          ? int.tryParse(bookingData['bookingId']) ?? 0
          : bookingData['bookingId'] ?? 0;
      print('Booking ID: $_bookingId');

      if (_bookingId == 0) throw Exception('Invalid Booking ID');

      // Handle payment
      final paymentId = response.paymentId ?? '';
      print('Payment ID: $paymentId');
      if (paymentId.isEmpty) throw Exception('Payment ID is missing');

      print('Creating payment...');
      final paymentData = await _createPayment(
        totalAmount,
        paymentId,
        isSuccessful: true,
      );
      print('Payment data: $paymentData');

      if (paymentData == null || paymentData['paymentId'] == null) {
        throw Exception('Failed to create payment');
      }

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
            paymentDate: DateTime.now().toString(),
            status: 'completed',
            paymentMethod: 'Razorpay',
            transactionId: paymentId,
          ),
        ),
      );
    } catch (e, stackTrace) {
      print('Payment processing error: $e');
      print('Stack trace: $stackTrace');
      _handlePaymentError(PaymentFailureResponse(
        500,
        'Payment processing failed: $e',
        {},
      ));
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  Future<Map<String, dynamic>> _createBooking(double totalAmount) async {
    try {
      // Validate all required parameters
      final userId = widget.userId ?? 0;
      final serviceId = widget.serviceId ?? 0;
      final providerId = widget.providerId ?? 0;
      final date = widget.date ?? '';
      final time = widget.time ?? '';
      final addressId = widget.addressId ?? 0;
      final scheduleId = widget.scheduleId ?? 0;

      if ([userId, serviceId, providerId, date, time, addressId, scheduleId]
              .contains(0) ||
          totalAmount <= 0) {
        throw Exception('Invalid booking data');
      }

      final response = await http.post(
        Uri.parse('${Config.apiUrl}/bookings'),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "userId": userId,
          "serviceId": serviceId,
          "providerId": providerId,
          "bookingDate": date,
          "status": "pending",
          "totalPrice": totalAmount,
          "time": time,
          "addressId": addressId,
          "scheduleId": scheduleId,
        }),
      );

      if (response.statusCode != 201) {
        throw Exception('Failed to create booking: ${response.statusCode}');
      }

      final Map<String, dynamic> data = json.decode(response.body);
      return data;
    } catch (e, stackTrace) {
      print('Error in createBooking: $e');
      print('Stack trace: $stackTrace');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _fetchPaymentDetails() async {
    try {
      final service = await _fetchService(widget.serviceId);
      final provider = await _fetchProvider(widget.providerId);

      final double travellingExp = 100.0;
      final double platformCharge = provider.price ?? 0 * 0.1;
      final double otherCharges = 25.0;
      final double totalAmount =
          (provider.price ?? 0) + travellingExp + platformCharge + otherCharges;

      return {
        'service': service,
        'provider': provider,
        'paymentBreakdown': {
          'basePrice': provider.price ?? 0,
          'travellingExp': travellingExp,
          'platformCharge': platformCharge,
          'otherCharges': otherCharges,
          'totalAmount': totalAmount,
        },
      };
    } catch (e) {
      _logError('Error fetching payment details', e);
      rethrow;
    }
  }

  Future<Service> _fetchService(int serviceId) async {
    return _fetchFromApi(
        '/services/$serviceId', (data) => Service.fromJson(data));
  }

  Future<ServiceProvider> _fetchProvider(int providerId) async {
    return _fetchFromApi('/service_providers/$providerId',
        (data) => ServiceProvider.fromJson(data));
  }

  Future<User> _fetchUserDetails(int userId) async {
    return _fetchFromApi('/users/$userId', (data) => User.fromJson(data));
  }

  Future<T> _fetchFromApi<T>(
      String path, T Function(Map<String, dynamic>) fromJson) async {
    try {
      final response = await http.get(Uri.parse('${Config.apiUrl}$path'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data =
            response.body.isNotEmpty ? json.decode(response.body) : {};
        if (data.isEmpty) throw Exception('No data returned from the API');
        return fromJson(data);
      } else {
        throw Exception(
            'Failed to load data, status code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching data from $path: $e');
      rethrow;
    }
  }

  void _logError(String message, dynamic error) {
    debugPrint('$message: $error');
  }

  Future<void> _handlePaymentError(PaymentFailureResponse response) async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);

    try {
      // Get payment details even for failed payments
      final paymentDetails = await paymentDetailsFuture;
      final totalAmount =
          paymentDetails['paymentBreakdown']['totalAmount'] ?? 0.0;

      // Create booking for failed payment if not already created
      if (_bookingId == null) {
        final bookingData = await _createBooking(totalAmount);
        _bookingId = bookingData['bookingId'] is String
            ? int.tryParse(bookingData['bookingId']) ?? 0
            : bookingData['bookingId'] ?? 0;
      }

      if (_bookingId == 0) {
        throw Exception('Invalid Booking ID for failed payment');
      }

      // Create payment record for failed transaction
      final paymentData = await _createPayment(
        totalAmount,
        'failed_${DateTime.now().millisecondsSinceEpoch}', // Generate unique ID for failed payment
        isSuccessful: false,
      );

      if (paymentData == null || paymentData['paymentId'] == null) {
        throw Exception('Failed to record payment failure');
      }

      // Log payment failure details
      print('Payment failure recorded:');
      print('Error Code: ${response.code}');
      print('Error Message: ${response.message}');
      print('Payment ID: ${paymentData['paymentId']}');
      print('Booking ID: $_bookingId');

      if (!mounted) return;

      // Navigate to failure page with only the supported parameters
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => PaymentFailurePage(
            userId: widget.userId,
            errorMessage: response.message ?? 'Payment failed',
          ),
        ),
      );
    } catch (e, stackTrace) {
      print('Error handling payment failure: $e');
      print('Stack trace: $stackTrace');

      if (!mounted) return;

      // Fallback navigation
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => PaymentFailurePage(
            userId: widget.userId,
            errorMessage: 'Payment failed: ${response.message}',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

// Existing _createPayment method
  Future<Map<String, dynamic>> _createPayment(
    double amount,
    String transactionId, {
    bool isSuccessful = true,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${Config.apiUrl}/payments'),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "bookingId": _bookingId ?? 0,
          "userId": widget.userId ?? 0,
          "serviceId": widget.serviceId ?? 0,
          "providerId": widget.providerId ?? 0,
          "paymentDate": DateTime.now().toIso8601String(),
          "amount": amount,
          "status": isSuccessful ? "completed" : "failed",
          "paymentMethod": "Razorpay",
          "transactionId": transactionId,
        }),
      );

      if (response.statusCode == 201) {
        final Map<String, dynamic> data = json.decode(response.body);
        return data;
      } else {
        throw Exception(
          'Failed to create payment record, Status Code: ${response.statusCode}',
        );
      }
    } catch (e, stackTrace) {
      print('Error creating payment record: $e');
      print('Stack trace: $stackTrace');
      rethrow;
    }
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
            _buildDetailRow('Service', service.name),
            _buildDetailRow('Provider', provider.name),
            _buildDetailRow('Scheduled on', widget.date),
            _buildDetailRow('Scheduled at', widget.time),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text(value),
      ],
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
            _buildDetailRow('Address ID', widget.addressId.toString()),
            _buildDetailRow('Schedule ID', widget.scheduleId.toString()),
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
            _buildDetailRow(
                'Base Price', paymentBreakdown['basePrice'].toString()),
            _buildDetailRow(
                'Travelling Exp', paymentBreakdown['travellingExp'].toString()),
            _buildDetailRow('Platform Charge',
                paymentBreakdown['platformCharge'].toString()),
            _buildDetailRow(
                'Other Charges', paymentBreakdown['otherCharges'].toString()),
            _buildDetailRow(
                'Total Amount', paymentBreakdown['totalAmount'].toString()),
          ],
        ),
      ),
    );
  }
}
