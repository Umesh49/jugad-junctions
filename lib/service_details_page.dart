import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:jugad_junction/provider/service_provider_selection_page.dart';
import 'package:jugad_junction/theme/theme.dart';

import 'config.dart';
import 'models/Service.dart';

class ServiceDetailsPage extends StatefulWidget {
  final int serviceId;
  final int userId;

  const ServiceDetailsPage({
    Key? key,
    required this.serviceId,
    required this.userId,
  }) : super(key: key);

  @override
  _ServiceDetailsPageState createState() => _ServiceDetailsPageState();
}

class _ServiceDetailsPageState extends State<ServiceDetailsPage> {
  late Future<Service> _serviceFuture;
  late Future<List<Service>> _popularServicesFuture;
  late Future<double> _averageRatingFuture;
  late Future<Map<int, double>>
      _popularServicesRatingsFuture; // Ratings for popular services

  @override
  void initState() {
    super.initState();
    _serviceFuture = fetchServiceDetails();
    _popularServicesFuture = fetchPopularServices();
    _averageRatingFuture = fetchAverageRating(widget.serviceId);
    _popularServicesRatingsFuture =
        fetchPopularServicesRatings(); // Initialize the ratings
  }

  Future<Service> fetchServiceDetails() async {
    try {
      final response = await http.get(
        Uri.parse('${Config.apiUrl}/services/${widget.serviceId}'),
      );
      if (response.statusCode == 200) {
        final serviceData = json.decode(response.body);
        return Service.fromJson(serviceData['data']);
      } else {
        throw Exception('Failed to load service details');
      }
    } catch (e) {
      throw Exception('Error fetching service details: $e');
    }
  }

  Future<List<Service>> fetchPopularServices() async {
    try {
      final response = await http.get(
        Uri.parse('${Config.apiUrl}/popular-services?limit=4'),
      );
      if (response.statusCode == 200) {
        final popularServicesData = json.decode(response.body)['data'] as List;
        return popularServicesData
            .map((data) => Service.fromJson(data))
            .toList();
      } else {
        throw Exception('Failed to load popular services');
      }
    } catch (e) {
      throw Exception('Error fetching popular services: $e');
    }
  }

  Future<double> fetchAverageRating(int serviceId) async {
    try {
      final response =
          await http.get(Uri.parse('${Config.apiUrl}/services/$serviceId'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['data']['averageRating'] ?? 0.0;
      } else {
        throw Exception('Failed to load rating');
      }
    } catch (e) {
      print('Error fetching rating: $e');
      return 0.0;
    }
  }

  Future<Map<int, double>> fetchPopularServicesRatings() async {
    try {
      final popularServices = await fetchPopularServices();
      final ratings = <int, double>{};
      for (var service in popularServices) {
        final response = await http.get(
          Uri.parse('${Config.apiUrl}/services/${service.serviceId}'),
        );
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          ratings[service.serviceId!] = data['data']['averageRating'] ?? 0.0;
        } else {
          ratings[service.serviceId!] = 0.0;
        }
      }
      return ratings;
    } catch (e) {
      print('Error fetching ratings for popular services: $e');
      return {};
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          SliverToBoxAdapter(
            child: FutureBuilder<Service>(
              future: _serviceFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                } else if (snapshot.hasData) {
                  final service = snapshot.data!;
                  return _buildServiceDetailsContent(service);
                } else {
                  return const Center(child: Text('No data available'));
                }
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildSelectProviderButton(context),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 240.0,
      floating: false,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          'Service Details',
          style: AppTheme.textTheme.headlineSmall?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            shadows: [
              Shadow(
                blurRadius: 10.0,
                color: Colors.black.withOpacity(0.5),
                offset: Offset(2.0, 2.0),
              ),
            ],
          ),
        ),
        background: FutureBuilder<Service>(
          future: _serviceFuture,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    '${Config.apiUrl}/${snapshot.data!.imageUrl}',
                    fit: BoxFit.cover,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.7),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            } else {
              return Container(color: AppTheme.primaryColor);
            }
          },
        ),
      ),
    );
  }

  Widget _buildServiceDetailsContent(Service service) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.mediumSpacing),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildServiceCard(service),
          const SizedBox(height: AppTheme.largeSpacing),
          Text(
            'Popular Services',
            style: AppTheme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.textColor,
            ),
          ),
          const SizedBox(height: AppTheme.mediumSpacing),
          _buildPopularServicesGrid(),
        ],
      ),
    );
  }

  Widget _buildServiceCard(Service service) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.mediumBorderRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.mediumSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              service.name,
              style: AppTheme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.textColor,
              ),
            ),
            const SizedBox(height: AppTheme.smallSpacing),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '₹${service.price.toStringAsFixed(2)}',
                  style: AppTheme.textTheme.titleLarge?.copyWith(
                    color: AppTheme.secondaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                FutureBuilder<double>(
                  future: _averageRatingFuture, // Fetch average rating here
                  builder: (context, ratingSnapshot) {
                    if (ratingSnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return Row(
                        children: const [
                          CircularProgressIndicator(),
                        ],
                      );
                    } else if (ratingSnapshot.hasError) {
                      return Text('Error: ${ratingSnapshot.error}');
                    } else if (ratingSnapshot.hasData) {
                      final averageRating = ratingSnapshot.data!;
                      return Row(
                        children: [
                          Icon(Icons.star,
                              color: Colors.amber,
                              size: AppTheme.smallIconSize),
                          Text(
                            averageRating.toStringAsFixed(1),
                            style: AppTheme.textTheme.titleMedium,
                          ),
                        ],
                      );
                    } else {
                      return Row(
                        children: const [
                          Icon(Icons.star, color: Colors.amber),
                          Text('No Rating'),
                        ],
                      );
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: AppTheme.smallSpacing),
            Text(
              service.longDescription ?? 'No description available',
              style: AppTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.textColorLight,
                height: 1.5,
              ),
            ),
            const SizedBox(height: AppTheme.mediumSpacing),
            Text(
              'Features',
              style: AppTheme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.textColor,
              ),
            ),
            const SizedBox(height: AppTheme.smallSpacing),
            ...service.features.map((feature) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle,
                          color: AppTheme.successColor,
                          size: AppTheme.smallIconSize),
                      const SizedBox(width: AppTheme.smallSpacing),
                      Expanded(
                        child: Text(
                          feature,
                          style: AppTheme.textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textColorLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildPopularServicesGrid() {
    return FutureBuilder<List<Service>>(
      future: _popularServicesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
          final services = snapshot.data!;
          return FutureBuilder<Map<int, double>>(
            future: _popularServicesRatingsFuture,
            builder: (context, ratingsSnapshot) {
              if (ratingsSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (ratingsSnapshot.hasError) {
                return Center(child: Text('Error: ${ratingsSnapshot.error}'));
              } else if (ratingsSnapshot.hasData) {
                final ratings = ratingsSnapshot.data!;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: AppTheme.mediumSpacing,
                    mainAxisSpacing: AppTheme.mediumSpacing,
                    childAspectRatio: 0.75,
                  ),
                  itemCount: services.length,
                  itemBuilder: (context, index) {
                    final service = services[index];
                    final rating = ratings[service.serviceId];
                    return _buildPopularServiceCard(service, rating);
                  },
                );
              } else {
                return const Center(child: Text('No ratings available'));
              }
            },
          );
        } else {
          return const Center(child: Text('No popular services available'));
        }
      },
    );
  }

  Widget _buildPopularServiceCard(Service service, double? rating) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ServiceDetailsPage(
              serviceId: service.serviceId!,
              userId: widget.userId,
            ),
          ),
        );
      },
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.mediumBorderRadius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppTheme.mediumBorderRadius)),
              child: Image.network(
                '${Config.apiUrl}/${service.imageUrl}',
                fit: BoxFit.cover,
                height: 170,
                width: double.infinity,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppTheme.smallSpacing),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.name,
                    style: AppTheme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textColor,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppTheme.smallSpacing),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '₹${service.price.toStringAsFixed(2)}',
                        style: AppTheme.textTheme.titleSmall?.copyWith(
                          color: AppTheme.secondaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Row(
                        children: [
                          Icon(Icons.star,
                              color: Colors.amber,
                              size: AppTheme.smallIconSize),
                          Text(
                            rating?.toStringAsFixed(1) ?? 'No Rating',
                            style: AppTheme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectProviderButton(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.mediumSpacing),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        boxShadow: AppTheme.softShadow,
      ),
      child: ElevatedButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => ServiceProviderSelectionPage(
                serviceId: widget.serviceId,
                userId: widget.userId,
              ),
            ),
          );
        },
        style: AppTheme.elevatedButtonTheme.style,
        child: const Text('Select Service Provider'),
      ),
    );
  }
}
