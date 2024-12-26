import 'dart:convert';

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

  @override
  void initState() {
    super.initState();
    _providerFuture = _fetchProviderDetails(widget.providerId);
  }

  Future<Map<String, dynamic>> _fetchProviderDetails(int providerId) async {
    final response = await http.get(
      Uri.parse('${Config.apiUrl}/service_providers/${providerId}'),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to fetch provider details');
    }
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
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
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
                          _buildPastWorks(provider),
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
          ? NetworkImage(imageUrl)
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
    return PremiumCard(
      useGlassmorphism: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPoint('Experience', '${provider['experience']} years'),
          _buildPoint('Specialities',
              provider['specialities']?.join(', ') ?? 'No specialities listed'),
          _buildPoint('Address', provider['address'] ?? 'N/A'),
          _buildPoint('Availability', provider['availability'] ?? 'N/A'),
          _buildPoint('Contact', provider['contact'] ?? 'N/A'),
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
    final works = provider['recentWorks'] as List? ?? [];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.smallSpacing),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Past Works',
            style: AppTheme.textTheme.titleLarge?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: AppTheme.smallSpacing),
          works.isEmpty
              ? Text(
                  'No past works available.',
                  style: AppTheme.textTheme.bodyMedium
                      ?.copyWith(color: Colors.white),
                )
              : GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: AppTheme.smallSpacing,
                    mainAxisSpacing: AppTheme.smallSpacing,
                  ),
                  itemCount: works.length,
                  itemBuilder: (context, index) {
                    return Container(
                      decoration: BoxDecoration(
                        borderRadius:
                            BorderRadius.circular(AppTheme.smallBorderRadius),
                        image: DecorationImage(
                          image: NetworkImage(works[index]),
                          fit: BoxFit.cover,
                        ),
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }
}
