import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../config.dart';
import '../models/Service.dart';
import '../models/ServiceProvider.dart';
import '../theme/theme.dart';

class BookingDetailsPage extends StatefulWidget {
  final int bookingId;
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
  bool _hasGivenFeedback = false;
  double _rating = 0.0;
  String _comment = '';
  late String bookingStatus;

  @override
  void initState() {
    super.initState();
    _bookingData = _fetchAllDetails();
  }

  Future<Map<String, dynamic>> fetchBookingDetails(int bookingId) async {
    final response =
        await http.get(Uri.parse('${Config.apiUrl}/bookings/$bookingId'));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data != null) {
        print('Booking Data: ${json.encode(data)}');
        return data;
      } else {
        throw Exception('Booking not found');
      }
    } else {
      throw Exception('Failed to load booking details');
    }
  }

  Future<Map<String, dynamic>> _fetchAllDetails() async {
    try {
      final bookingResponse = await fetchBookingDetails(widget.bookingId);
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
          bookingStatus = booking['status'] ?? 'N/A'; // Set status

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
                    if (bookingStatus.toLowerCase() == 'pending' &&
                        !_hasGivenFeedback)
                      _buildFeedbackSection(),
                    if (bookingStatus.toLowerCase() == 'completed' ||
                        bookingStatus.toLowerCase() == 'in-progress')
                      _buildPhotoButton(),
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
        SnackBar(content: Text('Photo taken successfully.')),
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

                try {
                  final response = await http.patch(
                    Uri.parse(
                        '${Config.apiUrl}/bookings/${widget.bookingId}/cancel'),
                  );

                  if (response.statusCode == 200) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Booking cancelled successfully')),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to cancel booking')),
                    );
                  }
                } catch (e) {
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
    if (date == null) return null;
    try {
      final parsedDate = DateTime.parse(date);
      final formattedDate = DateFormat.yMMMd().format(parsedDate);
      return formattedDate;
    } catch (e) {
      return null;
    }
  }

  Widget _buildFeedbackSection() {
    if (bookingStatus.toLowerCase() != 'pending' || _hasGivenFeedback) {
      return SizedBox.shrink();
    }

    return _buildDetailSection(
      title: 'Feedback',
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            'Please share your feedback about the service',
            style: AppTheme.textTheme.bodyMedium,
          ),
        ),
        ElevatedButton(
          onPressed: _showFeedbackDialog,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryColor,
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          child: Text('Give Feedback'),
        ),
      ],
    );
  }

  Widget _buildPhotoButton() {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: ElevatedButton(
        onPressed: _takePhoto,
        child: const Text('Add Photo'),
      ),
    );
  }

  void _showFeedbackDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Service Feedback'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Rate your experience',
                  style: AppTheme.textTheme.titleMedium,
                ),
                SizedBox(height: 16),
                RatingBar.builder(
                  initialRating: _rating,
                  minRating: 1,
                  direction: Axis.horizontal,
                  allowHalfRating: true,
                  itemCount: 5,
                  itemSize: 40,
                  itemBuilder: (context, _) => Icon(
                    Icons.star,
                    color: Colors.amber,
                  ),
                  onRatingUpdate: (rating) {
                    setState(() {
                      _rating = rating;
                    });
                  },
                ),
                SizedBox(height: 16),
                TextField(
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Share your experience...',
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.grey[100],
                  ),
                  onChanged: (value) {
                    setState(() {
                      _comment = value;
                    });
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (_rating > 0 && _comment.isNotEmpty) {
                  _submitFeedback();
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Please provide both rating and comment'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: Text('Submit'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _submitFeedback() async {
    try {
      final bookingData = (await _bookingData)['booking'];

      final response = await http.post(
        Uri.parse('${Config.apiUrl}/ratingReviews'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'bookingId': widget.bookingId,
          'providerId': bookingData['providerId'],
          'userId': widget.userId,
          'rating': _rating,
          'reviewText': _comment,
        }),
      );

      if (response.statusCode == 201) {
        setState(() {
          _hasGivenFeedback = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Thank you for your feedback!'),
            backgroundColor: Colors.green,
          ),
        );
      } else if (response.statusCode == 409) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text('You have already provided feedback for this booking'),
            backgroundColor: Colors.orange,
          ),
        );
      } else {
        throw Exception('Failed to submit feedback');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error submitting feedback: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
