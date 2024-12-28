import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../config.dart';
import '../models/Service.dart';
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

class _BookingDetailsPageState extends State<BookingDetailsPage>
    with SingleTickerProviderStateMixin {
  late Future<Map<String, dynamic>> _bookingData;
  bool _isCancelled = false;

  @override
  void initState() {
    super.initState();
    _bookingData = _fetchAllDetails();
  }

  Future<Map<String, dynamic>> _fetchAllDetails() async {
    try {
      final bookingResponse = await fetchBookingDetails(widget.userId);
      final providerResponse =
          await fetchProviderDetails(bookingResponse['providerId']);
      final serviceResponse =
          await fetchServiceDetails(bookingResponse['serviceId']);

      return {
        'booking': bookingResponse,
        'provider': providerResponse,
        'service': serviceResponse,
      };
    } catch (e) {
      throw Exception('Failed to load booking details: $e');
    }
  }

  Future<Map<String, dynamic>> fetchBookingDetails(int userId) async {
    final response =
        await http.get(Uri.parse('${Config.apiUrl}/bookings?userId=$userId'));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      if (data.isNotEmpty) {
        return data.first; // Assuming the first item is the relevant booking
      } else {
        throw Exception('No bookings found');
      }
    } else {
      throw Exception('Failed to load booking details');
    }
  }

  Future<ServiceProvider> fetchProviderDetails(int providerId) async {
    final response = await http
        .get(Uri.parse('${Config.apiUrl}/service_providers/$providerId'));

    if (response.statusCode == 200) {
      return ServiceProvider.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load provider details');
    }
  }

  Future<Service> fetchServiceDetails(int serviceId) async {
    final response =
        await http.get(Uri.parse('${Config.apiUrl}/services/$serviceId'));

    if (response.statusCode == 200) {
      return Service.fromJson(json.decode(response.body)['data']);
    } else {
      throw Exception('Failed to load service details');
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
        title: Text('Booking Details',
            style: AppTheme.textTheme.headlineMedium
                ?.copyWith(color: Colors.white)),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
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
                    Text('Error loading booking details',
                        style: AppTheme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(snapshot.error.toString(),
                        textAlign: TextAlign.center,
                        style: AppTheme.textTheme.bodyMedium),
                  ],
                ),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: Text('No booking data available'));
          }

          final booking = snapshot.data!['booking'];
          final provider = snapshot.data!['provider'] as ServiceProvider;
          final service = snapshot.data!['service'] as Service;
          final bookingStatus =
              booking['status'] ?? 'N/A'; // Define bookingStatus here

          return Stack(
            children: [
              Container(
                height: 150,
                color: AppTheme.primaryColor,
              ),
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                    'Booking #${booking['bookingId'] ?? 'N/A'}',
                                    style: AppTheme.textTheme.titleLarge),
                                _buildStatusBadge(bookingStatus),
                              ],
                            ),
                            const Divider(height: 24),
                            _buildDetailItem(
                                label: 'Date',
                                value:
                                    _parseDate(booking['bookingDate']) ?? 'N/A',
                                icon: Icons.calendar_today),
                            _buildDetailItem(
                                label: 'Total Amount',
                                value:
                                    '₹${(booking['totalPrice'] ?? 0.0).toStringAsFixed(2)}',
                                icon: Icons.attach_money),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildDetailSection(
                      title: 'Service Details',
                      children: [
                        _buildDetailItem(
                            label: 'Service Name',
                            value: service.name ?? 'N/A',
                            icon: Icons.cleaning_services),
                        _buildDetailItem(
                            label: 'Service Features',
                            value: service.features.isNotEmpty
                                ? service.features[0]
                                : 'No features available',
                            icon: Icons.description),
                        if (service.features.length > 1)
                          _buildDetailItem(
                              label: 'Feature 2',
                              value: service.features[1],
                              icon: Icons.description),
                        if (service.features.length > 2)
                          _buildDetailItem(
                              label: 'Feature 3',
                              value: service.features[2],
                              icon: Icons.description),
                        _buildDetailItem(
                            label: 'Service Duration',
                            value: '${service.duration ?? 60} minutes',
                            icon: Icons.access_alarm),
                        _buildDetailItem(
                            label: 'Service Description',
                            value: service.description ??
                                'No description available',
                            icon: Icons.text_snippet),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildDetailSection(
                      title: 'Service Provider',
                      children: [
                        _buildDetailItem(
                            label: 'Name',
                            value: provider.name ?? 'N/A',
                            icon: Icons.person),
                        _buildDetailItem(
                            label: 'Phone',
                            value: provider.phone ?? 'N/A',
                            icon: Icons.phone),
                        _buildDetailItem(
                            label: 'Email',
                            value: provider.email ?? 'N/A',
                            icon: Icons.email),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
              // Bottom navigation bar inside the builder method
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 5, vertical: 16),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _takePhoto,
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('Add Photo'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.secondaryColor,
                          foregroundColor: Colors.white,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: bookingStatus.toLowerCase() == 'cancelled'
                            ? null
                            : _showCancelConfirmation,
                        icon: const Icon(Icons.cancel),
                        label: const Text('Cancel Booking'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              bookingStatus.toLowerCase() == 'cancelled'
                                  ? Colors.grey
                                  : AppTheme.errorColor,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _takePhoto() async {
    final ImagePicker _picker = ImagePicker();
    final XFile? photo = await _picker.pickImage(source: ImageSource.camera);

    if (photo != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                'Photo taken successfully. Upload functionality to be implemented.')),
      );
    }
  }

  void _showCancelConfirmation() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Cancel Booking'),
          content: Text('Are you sure you want to cancel this booking?'),
          actions: <Widget>[
            TextButton(
              child: Text('No'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text('Yes'),
              onPressed: () async {
                Navigator.of(context).pop();

                // Call the cancel booking API
                try {
                  final response = await http.patch(
                    Uri.parse(
                        '${Config.apiUrl}/bookings/${widget.bookingId}/cancel'),
                  );

                  if (response.statusCode == 200) {
                    // Show success message if cancellation was successful
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Booking cancelled successfully')),
                    );
                    setState(() {
                      _isCancelled = true; // Set the cancellation flag
                    });
                  } else {
                    // Show error message if cancellation failed
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to cancel booking')),
                    );
                  }
                } catch (e) {
                  // Show error message if the API call fails
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error occurred: $e')),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  String? _parseDate(String? date) {
    if (date == null || date.isEmpty) return null;

    DateTime? parsedDate = DateTime.tryParse(date);
    if (parsedDate == null) {
      return null;
    }

    return DateFormat('MMM dd, yyyy').format(parsedDate);
  }
}
