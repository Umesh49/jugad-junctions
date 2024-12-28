import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:lucide_icons/lucide_icons.dart';

import '../components/premium_card.dart';
import '../config.dart';
import '../models/Booking.dart';
import '../theme/theme.dart';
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
      backgroundColor:
          AppTheme.backgroundColor, // Use background color from AppTheme
      body: SafeArea(
        child: FutureBuilder<List<Booking>>(
          future: _bookingsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(
                child: Text('Error: ${snapshot.error}',
                    style: TextStyle(color: Colors.white)),
              );
            } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
              return _buildOrderList(snapshot.data!);
            }
            return Center(
                child: Text('No bookings found.',
                    style: TextStyle(color: Colors.white)));
          },
        ),
      ),
    );
  }

  Widget _buildOrderList(List<Booking> bookings) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          backgroundColor:
              AppTheme.primaryColor, // Use primary color for AppBar
          title: Text('Bookings & Payments',
              style: AppTheme.textTheme.headlineSmall
                  ?.copyWith(color: Colors.white)),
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
        child: Container(
          padding: const EdgeInsets.all(AppTheme.mediumSpacing),
          decoration: BoxDecoration(
            color:
                AppTheme.surfaceColor, // Use surface color for card background
            borderRadius: BorderRadius.circular(AppTheme.mediumBorderRadius),
            boxShadow: AppTheme.mediumShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with Booking ID and Status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Booking ID: ${booking.bookingId}', // Display Booking ID
                    style: AppTheme.textTheme.headlineSmall?.copyWith(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.bold),
                  ),
                  _buildStatusChip(booking.status),
                ],
              ),
              const SizedBox(height: AppTheme.mediumSpacing),

              // Service and Provider Information
              _buildInfoRow(Icons.miscellaneous_services,
                  'Service: ${booking.serviceName}', AppTheme.textColor),
              const SizedBox(height: AppTheme.smallSpacing),
              _buildInfoRow(Icons.person, 'Provider: ${booking.providerName}',
                  AppTheme.textColorLight),

              const SizedBox(height: AppTheme.mediumSpacing),

              // Booking Amount and Date
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Price: ₹${booking.totalPrice.toStringAsFixed(2)}',
                    style: AppTheme.textTheme.bodyLarge?.copyWith(
                        color: AppTheme.secondaryColor,
                        fontWeight: FontWeight.bold),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Date: ${booking.formattedDate}',
                        style: AppTheme.textTheme.bodySmall
                            ?.copyWith(color: AppTheme.textColorLight),
                      ),
                      Text(
                        'Time: ${booking.formattedTime}',
                        style: AppTheme.textTheme.bodySmall
                            ?.copyWith(color: AppTheme.textColorLight),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.largeSpacing),

              // Action Buttons for View Details and Contact Support
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildActionButton(LucideIcons.fileText, 'View Details', () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BookingDetailsPage(
                          bookingId: booking.bookingId.toString(),
                          userId: widget.userId,
                        ),
                      ),
                    );
                  }),
                  _buildActionButton(
                      LucideIcons.messageCircle, 'Contact Support', () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HelpSupportPage(),
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper method to display service and provider information in a row with icons
  Widget _buildInfoRow(IconData icon, String label, Color textColor) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primaryColor, size: AppTheme.mediumIconSize),
        const SizedBox(width: AppTheme.smallSpacing),
        Expanded(
          child: Text(
            label,
            style: AppTheme.textTheme.bodyMedium?.copyWith(color: textColor),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  // Status Chip with Icon and Color Based on Status
  Widget _buildStatusChip(String status) {
    Color chipColor;
    IconData statusIcon;
    switch (status.toLowerCase()) {
      case 'completed':
        chipColor = AppTheme.successColor; // Use success color for completed
        statusIcon = LucideIcons.checkCircle;
        break;
      case 'pending':
        chipColor = AppTheme.warningColor; // Use warning color for pending
        statusIcon = LucideIcons.clock;
        break;
      case 'in progress':
        chipColor = AppTheme.infoColor; // Use info color for in progress
        statusIcon = LucideIcons.loader;
        break;
      case 'scheduled':
        chipColor =
            AppTheme.secondaryColor; // Use secondary color for scheduled
        statusIcon = LucideIcons.calendar;
        break;
      default:
        chipColor = AppTheme.greyColor; // Use grey color for undefined status
        statusIcon = LucideIcons.helpCircle;
    }

    return Chip(
      avatar:
          Icon(statusIcon, size: AppTheme.smallIconSize, color: Colors.white),
      label: Text(
        status,
        style: AppTheme.textTheme.bodyMedium
            ?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      backgroundColor: chipColor,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    );
  }

  // Action Buttons for View Details and Contact Support
  Widget _buildActionButton(
      IconData icon, String label, VoidCallback onPressed) {
    return Column(
      children: [
        ElevatedButton.icon(
          icon: Icon(icon, color: Colors.white),
          label: Text(
            label,
            style: TextStyle(color: Colors.white),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryColor,
            padding: const EdgeInsets.all(8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.mediumBorderRadius),
            ),
            elevation: 4,
          ),
          onPressed: onPressed,
        ),
      ],
    );
  }

// Fetch bookings data from API
  Future<List<Booking>> fetchBookings(int userId) async {
    final response =
        await http.get(Uri.parse('${Config.apiUrl}/bookings?userId=$userId'));
    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      List<Booking> bookings =
          data.map((json) => Booking.fromJson(json)).toList();

      bookings.sort((a, b) {
        return (b.bookingId ?? 0).compareTo(a.bookingId ?? 0);
      });

      return bookings;
    } else {
      throw Exception(
          'Failed to fetch bookings. Status: ${response.statusCode}');
    }
  }
}
