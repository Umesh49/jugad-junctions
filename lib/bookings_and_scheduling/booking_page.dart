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

class BookingsPage extends StatefulWidget {
  final int userId;

  const BookingsPage({Key? key, required this.userId}) : super(key: key);

  @override
  _BookingsPageState createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage> {
  late Future<List<Booking>> _bookingsFuture;

  @override
  void initState() {
    super.initState();
    _bookingsFuture = fetchBookings(widget.userId);
  }

  // Function to refresh data
  Future<void> _refreshData() async {
    setState(() {
      _bookingsFuture = fetchBookings(widget.userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshData,
          child: FutureBuilder<List<Booking>>(
            future: _bookingsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return _buildErrorState(snapshot.error.toString());
              }

              final bookings = snapshot.data;

              if (bookings == null || bookings.isEmpty) {
                return _buildEmptyState();
              }

              return CustomScrollView(
                slivers: [
                  _buildAppBar(),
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
            },
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      backgroundColor: AppTheme.primaryColor,
      title: const Text('Bookings'),
      floating: true,
      automaticallyImplyLeading: false,
    );
  }

  Widget _buildEmptyState() {
    return CustomScrollView(
      slivers: [
        _buildAppBar(),
        SliverFillRemaining(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 64,
                  color: Colors.black,
                ),
                const SizedBox(height: 16),
                const Text(
                  'No data to show.',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState(String error) {
    return CustomScrollView(
      slivers: [
        _buildAppBar(),
        SliverFillRemaining(
          child: Center(
            child: Text(
              'Error: $error',
              style: const TextStyle(color: Colors.white),
              textAlign: TextAlign.center,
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
          padding: const EdgeInsets.all(AppTheme.largeBorderRadius),
          decoration: BoxDecoration(
            color: AppTheme.surfaceColor,
            borderRadius: BorderRadius.circular(AppTheme.mediumBorderRadius),
            border: Border.all(
              color: Colors.black
                  .withAlpha(25), // Light border color (opacity ~0.1)
              width: 1, // Adjust the width of the border
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black
                    .withAlpha(25), // Light shadow color (opacity ~0.1)
                blurRadius: 8, // Softens the shadow
                offset: const Offset(0, 4), // Slight offset to create depth
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Booking ID: ${booking.bookingId}',
                    style: AppTheme.textTheme.headlineSmall?.copyWith(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.bold),
                  ),
                  _buildStatusChip(booking.status),
                ],
              ),
              const SizedBox(height: AppTheme.mediumSpacing),
              _buildInfoRow(Icons.miscellaneous_services,
                  'Service: ${booking.serviceName}', AppTheme.textColor),
              const SizedBox(height: AppTheme.smallSpacing),
              _buildInfoRow(Icons.person, 'Provider: ${booking.providerName}',
                  AppTheme.textColorLight),
              const SizedBox(height: AppTheme.mediumSpacing),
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildActionButton(LucideIcons.fileText, 'View Details', () {
                    print(
                        'Navigating to BookingDetailsPage with bookingId: ${booking.bookingId}');
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BookingDetailsPage(
                          bookingId: booking.bookingId!,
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

  Widget _buildStatusChip(String status) {
    Color chipColor;
    IconData statusIcon;
    switch (status.toLowerCase()) {
      case 'completed':
        chipColor = AppTheme.successColor;
        statusIcon = LucideIcons.checkCircle;
        break;
      case 'pending':
        chipColor = AppTheme.warningColor;
        statusIcon = LucideIcons.clock;
        break;
      case 'in progress':
        chipColor = AppTheme.infoColor;
        statusIcon = LucideIcons.loader;
        break;
      case 'scheduled':
        chipColor = AppTheme.secondaryColor;
        statusIcon = LucideIcons.calendar;
        break;
      default:
        chipColor = AppTheme.greyColor;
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

  Widget _buildActionButton(
      IconData icon, String label, VoidCallback onPressed) {
    return ElevatedButton.icon(
      icon: Icon(icon, color: Colors.white),
      label: Text(label, style: const TextStyle(color: Colors.white)),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.primaryColor,
        padding: const EdgeInsets.all(8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.mediumBorderRadius),
        ),
        elevation: 4,
      ),
      onPressed: onPressed,
    );
  }

  Future<List<Booking>> fetchBookings(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('${Config.apiUrl}/bookings?userId=$userId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as List<dynamic>;
        return data.map((json) => Booking.fromJson(json)).toList()
          ..sort((a, b) => (b.bookingId ?? 0).compareTo(a.bookingId ?? 0));
      } else if (response.statusCode == 404) {
        return [];
      } else {
        throw Exception(
            'Failed to fetch bookings. Status: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to fetch bookings: $e');
    }
  }
}
