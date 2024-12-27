import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart'; // For image caching
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:jugad_junction/theme/theme.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../components/premium_card.dart';
import '../config.dart';

class ServiceProviderProfilePage extends StatefulWidget {
  final int providerId;

  const ServiceProviderProfilePage({Key? key, required this.providerId})
      : super(key: key);

  @override
  _ServiceProviderProfilePageState createState() =>
      _ServiceProviderProfilePageState();
}

class _ServiceProviderProfilePageState
    extends State<ServiceProviderProfilePage> {
  late Future<Map<String, dynamic>> _providerFuture;
  late Future<List<dynamic>> _availabilityFuture;

  @override
  void initState() {
    super.initState();
    _providerFuture = _fetchProviderDetails(widget.providerId);
    _availabilityFuture = _fetchAvailabilityForToday(widget.providerId);
  }

  Future<Map<String, dynamic>> _fetchProviderDetails(int providerId) async {
    try {
      final response = await http
          .get(Uri.parse('${Config.apiUrl}/service_providers/$providerId'));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        print('Failed to load provider details: ${response.statusCode}');
        throw Exception('Failed to fetch provider details');
      }
    } catch (e) {
      print('Error fetching provider details: $e');
      throw Exception('Failed to fetch provider details');
    }
  }

  Future<List<dynamic>> _fetchAvailabilityForToday(int providerId) async {
    final today = DateTime.now();
    final formattedDate =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    final response = await http.get(Uri.parse(
        '${Config.apiUrl}/schedules?providerId=$providerId&date=$formattedDate'));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      print("Availability Data: $data"); // Log the response for debugging
      return data;
    } else {
      throw Exception('Failed to fetch availability');
    }
  }

  Widget _buildAvailability(List<dynamic> availabilityData) {
    final availableSlotsForToday = _getAvailableSlotsForToday(availabilityData);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.smallSpacing),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Availability Today',
            style: AppTheme.textTheme.titleLarge?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: AppTheme.smallSpacing),
          availableSlotsForToday.isEmpty
              ? Text(
                  'No availability data.',
                  style: AppTheme.textTheme.bodyMedium
                      ?.copyWith(color: Colors.white70),
                )
              : Column(
                  children: availableSlotsForToday.map((slot) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: AppTheme.smallSpacing),
                      child: PremiumCard(
                        useGlassmorphism: true,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${slot['startTime']} - ${slot['endTime']}',
                              style: AppTheme.textTheme.bodyMedium
                                  ?.copyWith(color: Colors.white),
                            ),
                            Text(
                              slot['isAvailable'] ? 'Available' : 'Booked',
                              style: AppTheme.textTheme.bodyMedium?.copyWith(
                                  color: slot['isAvailable']
                                      ? Colors.green
                                      : Colors.red),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getAvailableSlotsForToday(List schedules) {
    final today = DateTime.now();
    final availableSlotsForToday = <Map<String, dynamic>>[];

    for (var schedule in schedules) {
      final scheduleDate = DateTime.parse(schedule['availableDate']);
      if (scheduleDate.year == today.year &&
          scheduleDate.month == today.month &&
          scheduleDate.day == today.day) {
        // Ensure slots are converted to List<bool> if necessary
        final slots =
            List<bool>.from(schedule['slots']); // Convert to List<bool>
        availableSlotsForToday.addAll(_mapSlotsToTimeRange(slots));
      }
    }

    return availableSlotsForToday;
  }

  List<Map<String, dynamic>> _mapSlotsToTimeRange(List<bool> slots) {
    final timeRange = [
      '9:00 AM',
      '10:00 AM',
      '11:00 AM',
      '12:00 PM',
      '1:00 PM',
      '2:00 PM',
      '3:00 PM',
      '4:00 PM',
      '5:00 PM',
      '6:00 PM',
      '7:00 PM',
      '8:00 PM'
    ];

    final availableSlots = <Map<String, dynamic>>[];

    // Loop through the slots, mapping each to a time range
    for (int i = 0; i < slots.length; i++) {
      if (i < timeRange.length - 1) {
        availableSlots.add({
          'startTime': timeRange[i],
          'endTime': timeRange[i + 1],
          'isAvailable':
              !slots[i], // Available if the slot is false (not booked)
        });
      }
    }
    return availableSlots;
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
          child: FutureBuilder<Map<String, dynamic>>(
            future: _providerFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return _buildErrorState(snapshot.error);
              }
              if (!snapshot.hasData) {
                return _buildErrorState('No data available.');
              }

              final provider = snapshot.data!;

              return FutureBuilder<List<dynamic>>(
                future: _availabilityFuture,
                builder: (context, availabilitySnapshot) {
                  if (availabilitySnapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (availabilitySnapshot.hasError) {
                    return _buildErrorState(availabilitySnapshot.error);
                  }

                  final availabilityData = availabilitySnapshot.data ?? [];

                  return CustomScrollView(
                    slivers: [
                      SliverAppBar(
                        backgroundColor: Colors.transparent,
                        title: Text(
                          provider['name'],
                          style: AppTheme.textTheme.titleLarge
                              ?.copyWith(color: Colors.white),
                        ),
                        floating: true,
                        pinned: true,
                        expandedHeight: 290,
                        leading: IconButton(
                          icon:
                              const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                        flexibleSpace: FlexibleSpaceBar(
                          background: _buildProviderHeader(provider),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: AppTheme.mediumSpacing),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildAboutSection(provider),
                              _buildProviderInfo(provider),
                              _buildReviews(provider),
                              _buildAvailability(availabilityData),
                              _buildPastWorks(provider),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(Object? error) {
    return Center(
      child: Text(
        'Error: $error',
        style: AppTheme.textTheme.bodyLarge?.copyWith(color: Colors.white),
      ),
    );
  }

  Widget _buildProviderHeader(Map<String, dynamic> provider) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.mediumSpacing),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildProfileImage(provider['profileImage'], provider['name']),
          const SizedBox(height: AppTheme.mediumSpacing),
          Text(
            provider['name'],
            style:
                AppTheme.textTheme.headlineSmall?.copyWith(color: Colors.white),
          ),
          _buildRatingInfo(
            (provider['averageRating'] is int)
                ? (provider['averageRating'] as int).toDouble()
                : provider['averageRating'],
            provider['reviewCount'],
          ),
        ],
      ),
    );
  }

  Widget _buildProfileImage(String? imageUrl, String name) {
    return CircleAvatar(
      radius: 60,
      backgroundColor: Colors.white,
      backgroundImage: imageUrl != null && imageUrl.isNotEmpty
          ? NetworkImage('${Config.apiUrl}/$imageUrl')
          : null,
      child: imageUrl == null || imageUrl.isEmpty
          ? Text(name[0],
              style: TextStyle(fontSize: 32, color: AppTheme.primaryColor))
          : null,
    );
  }

  Widget _buildRatingInfo(double rating, int reviewCount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(LucideIcons.star, color: Colors.amber, size: 16),
        const SizedBox(width: 4),
        Text(
          '$rating ($reviewCount reviews)',
          style: AppTheme.textTheme.bodyMedium?.copyWith(color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildAboutSection(Map<String, dynamic> provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.smallSpacing),
      child: Text(
        'About ${provider['name']}',
        style: AppTheme.textTheme.titleLarge?.copyWith(color: Colors.white),
      ),
    );
  }

  Widget _buildProviderInfo(Map<String, dynamic> provider) {
    // Debugging: print the provider data to check the structure and values
    print('Provider Data: $provider');

    return PremiumCard(
      useGlassmorphism: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPoint('Experience', '${provider['experience']} years'),
          _buildPoint(
              'Speciality',
              provider['speciality'] ??
                  'Speciality not available'), // Fallback for null speciality
          _buildPoint('Price', '₹${provider['price']}'), // Show price in ₹
        ],
      ),
    );
  }

  Widget _buildPoint(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.smallSpacing),
      child: Row(
        children: [
          Text(
            '$title: ',
            style: AppTheme.textTheme.bodyMedium?.copyWith(color: Colors.white),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTheme.textTheme.bodyMedium
                  ?.copyWith(color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviews(Map<String, dynamic> provider) {
    final reviews = provider['recentReviews'] as List? ?? [];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.smallSpacing),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Reviews',
            style: AppTheme.textTheme.titleLarge?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: AppTheme.smallSpacing),
          reviews.isEmpty
              ? Text(
                  'No reviews available.',
                  style: AppTheme.textTheme.bodyMedium
                      ?.copyWith(color: Colors.white),
                )
              : Column(
                  children: reviews.map((review) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: AppTheme.smallSpacing),
                      child: PremiumCard(
                        useGlassmorphism: true,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              review['userName'],
                              style: AppTheme.textTheme.titleMedium
                                  ?.copyWith(color: Colors.white),
                            ),
                            Text(
                              review['reviewText'],
                              style: AppTheme.textTheme.bodyMedium
                                  ?.copyWith(color: Colors.white70),
                            ),
                            Row(
                              children: [
                                const Icon(LucideIcons.star,
                                    color: Colors.amber, size: 16),
                                Text(
                                  '${review['rating']}',
                                  style: AppTheme.textTheme.bodyMedium
                                      ?.copyWith(color: Colors.white),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
        ],
      ),
    );
  }

  Widget _buildPastWorks(Map<String, dynamic> provider) {
    List<dynamic> pastWorks = provider['recentWorks'] ?? [];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Past Works',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 12),
          pastWorks.isEmpty
              ? Text(
                  'No past works available.',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                )
              : SizedBox(
                  height: 200, // Adjust height based on your UI requirements
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: pastWorks.length,
                    itemBuilder: (context, index) {
                      final work = pastWorks[index];
                      final photoUrl = work['photoUrl'];
                      return Padding(
                        padding: const EdgeInsets.only(right: 12.0),
                        child: CachedNetworkImage(
                          imageUrl: photoUrl,
                          imageBuilder: (context, imageProvider) => Container(
                            width: 150,
                            height: 150,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              image: DecorationImage(
                                image: imageProvider,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          placeholder: (context, url) => Center(
                            child: CircularProgressIndicator(),
                          ),
                          errorWidget: (context, url, error) =>
                              Icon(Icons.error),
                        ),
                      );
                    },
                  ),
                ),
        ],
      ),
    );
  }
}
