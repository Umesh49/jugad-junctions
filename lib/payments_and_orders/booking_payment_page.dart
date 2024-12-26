import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:jugad_junction/theme/theme.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../components/premium_card.dart';
import '../config.dart';
import '../models/Booking.dart';
import '../user_section/help_support_page.dart';
import 'booking_details_page.dart';

class BookingPaymentPage extends StatefulWidget {
  final int userId;

  const BookingPaymentPage({Key? key, required this.userId}) : super(key: key);

  @override
  _BookingPaymentPageState createState() => _BookingPaymentPageState();
}

class _BookingPaymentPageState extends State<BookingPaymentPage> {
  late Future<List<Booking>> _bookingsFuture;

  @override
  void initState() {
    super.initState();
    _bookingsFuture = fetchBookings(widget.userId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: AppTheme.primaryGradient,
          ),
        ),
        child: SafeArea(
          child: FutureBuilder<List<Booking>>(
            future: _bookingsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(
                  child: Text('Error: ${snapshot.error}'),
                );
              } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                return _buildOrderList(snapshot.data!);
              }
              return Center(child: Text('No bookings found.'));
            },
          ),
        ),
      ),
    );
  }

  Widget _buildOrderList(List<Booking> bookings) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          backgroundColor: Colors.transparent,
          title: Text('Bookings & Payments',
              style:
                  AppTheme.textTheme.titleLarge?.copyWith(color: Colors.white)),
          floating: true,
        ),
        SliverPadding(
          padding: const EdgeInsets.all(AppTheme.mediumSpacing),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _buildOrderCard(bookings[index]),
              childCount: bookings.length,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOrderCard(Booking booking) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.mediumSpacing),
      child: PremiumCard(
        useGlassmorphism: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('ORD${booking.bookingId}',
                    style: AppTheme.textTheme.titleMedium
                        ?.copyWith(color: AppTheme.primaryColor)),
                _buildStatusChip(booking.status),
              ],
            ),
            const SizedBox(height: AppTheme.smallSpacing),
            Text('Service: ${booking.serviceId}',
                style: AppTheme.textTheme.titleLarge
                    ?.copyWith(color: Colors.white)),
            const SizedBox(height: AppTheme.smallSpacing),
            Text('Provider: ${booking.providerId}',
                style: AppTheme.textTheme.bodyLarge
                    ?.copyWith(color: Colors.white70)),
            const SizedBox(height: AppTheme.smallSpacing),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Amount: \$${booking.totalPrice.toStringAsFixed(2)}',
                    style: AppTheme.textTheme.bodyLarge?.copyWith(
                        color: AppTheme.secondaryColor,
                        fontWeight: FontWeight.bold)),
                Text('Date: ${booking.formattedDate}', // Display formatted date
                    style: AppTheme.textTheme.bodyMedium
                        ?.copyWith(color: Colors.white70)),
              ],
            ),
            const SizedBox(height: AppTheme.smallSpacing),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Time: ${booking.formattedTime}', // Display formatted time
                    style: AppTheme.textTheme.bodyMedium
                        ?.copyWith(color: Colors.white70)),
              ],
            ),
            const SizedBox(height: AppTheme.mediumSpacing),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildActionButton(LucideIcons.fileText, 'View Details', () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BookingDetailsPage(
                        bookingId: booking.bookingId.toString(),
                        userId: widget
                            .userId, // Pass the userId from the parent widget
                      ),
                    ),
                  );
                }),
                _buildActionButton(LucideIcons.messageCircle, 'Contact Support',
                    () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const HelpSupportPage()),
                  );
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color chipColor;
    IconData statusIcon;
    switch (status.toLowerCase()) {
      case 'completed':
        chipColor = Colors.green;
        statusIcon = LucideIcons.checkCircle;
        break;
      case 'pending':
        chipColor = Colors.orange;
        statusIcon = LucideIcons.clock;
        break;
      case 'in progress':
        chipColor = Colors.blue;
        statusIcon = LucideIcons.loader;
        break;
      case 'scheduled':
        chipColor = Colors.purple;
        statusIcon = LucideIcons.calendar;
        break;
      default:
        chipColor = Colors.grey;
        statusIcon = LucideIcons.helpCircle;
    }

    return Chip(
      avatar: Icon(statusIcon, size: 16, color: Colors.white),
      label: Text(
        status,
        style: AppTheme.textTheme.bodySmall
            ?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      backgroundColor: chipColor,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    );
  }

  Widget _buildActionButton(
      IconData icon, String label, VoidCallback onPressed) {
    return Column(
      children: [
        IconButton(
          icon: Icon(icon, color: AppTheme.accentColor),
          onPressed: onPressed,
        ),
        Text(label,
            style: AppTheme.textTheme.bodySmall?.copyWith(color: Colors.white)),
      ],
    );
  }

  Future<List<Booking>> fetchBookings(int userId) async {
    final response =
        await http.get(Uri.parse('${Config.apiUrl}/bookings?userId=$userId'));
    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      print('API Response: $data'); // Check the format here
      return data.map((json) => Booking.fromJson(json)).toList();
    } else {
      throw Exception(
          'Failed to fetch bookings. Status: ${response.statusCode}');
    }
  }
}
