import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:jugad_junction/category/category_page.dart';
import 'package:jugad_junction/config.dart';
import 'package:jugad_junction/models/Category.dart';
import 'package:jugad_junction/models/Service.dart';
import 'package:jugad_junction/service_details_page.dart';
import 'package:jugad_junction/theme/theme.dart';
import 'package:jugad_junction/user_section/notifications_page.dart';

class HomePage extends StatefulWidget {
  final int userId;

  const HomePage({Key? key, required this.userId}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Category> categories = [];
  List<Service> popularServices = [];
  List<Service> pastServices = [];
  String errorMessage = '';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final results = await Future.wait([
        http.get(Uri.parse('${Config.apiUrl}/categories')),
        http.get(Uri.parse('${Config.apiUrl}/popular-services')),
        http.get(Uri.parse('${Config.apiUrl}/past-services/${widget.userId}')),
      ]);

      final categoriesResponse = results[0];
      final popularServicesResponse = results[1];
      final pastServicesResponse = results[2];

      // Categories
      if (categoriesResponse.statusCode == 200) {
        final categoriesData = json.decode(categoriesResponse.body);
        setState(() {
          categories = categoriesData is List
              ? categoriesData
                  .map((category) => Category.fromJson(category))
                  .toList()
              : (categoriesData['data'] as List)
                  .map((category) => Category.fromJson(category))
                  .toList();
        });
      } else {
        throw Exception('Categories data not found');
      }

      // Popular Services
      if (popularServicesResponse.statusCode == 200) {
        final popularServicesData = json.decode(popularServicesResponse.body);
        setState(() {
          popularServices = popularServicesData is List
              ? popularServicesData
                  .map((service) => Service.fromJson(service))
                  .toList()
              : (popularServicesData['data'] as List)
                  .map((service) => Service.fromJson(service))
                  .toList();
        });
      } else {
        throw Exception('Failed to load popular services');
      }

      // Past Services
      if (pastServicesResponse.statusCode == 200) {
        final pastServicesData = json.decode(pastServicesResponse.body);
        print('Past Services Raw Data: $pastServicesData'); // Debug print

        setState(() {
          try {
            if (pastServicesData == null) {
              pastServices = [];
            }
            // Check if response is a direct list
            else if (pastServicesData is List) {
              pastServices = pastServicesData
                  .map((service) => Service.fromJson(service))
                  .toList();
            }
            // Check if response has data wrapper
            else if (pastServicesData['data'] != null &&
                pastServicesData['data'] is List) {
              pastServices = (pastServicesData['data'] as List)
                  .map((service) => Service.fromJson(service))
                  .toList();
            }
            // If none of the above, set empty list
            else {
              pastServices = [];
            }
          } catch (e) {
            print('Error parsing past services: $e');
            pastServices = [];
          }
        });
      } else {
        print('Past Services Error Status: ${pastServicesResponse.statusCode}');
        setState(() {
          pastServices = [];
        });
        throw Exception('Failed to load past services');
      }

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Error: ${e.toString()}';
        isLoading = false;
        pastServices = []; // Ensure we have an empty list even on error
      });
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
          child: isLoading
              ? _buildLoadingState()
              : errorMessage.isNotEmpty
                  ? _buildErrorState()
                  : RefreshIndicator(
                      onRefresh: fetchData,
                      child: CustomScrollView(
                        slivers: [
                          _buildAppBar(),
                          SliverToBoxAdapter(child: _buildHeroSection()),
                          SliverToBoxAdapter(child: _buildCategories()),
                          SliverToBoxAdapter(child: _buildPopularServices()),
                          SliverToBoxAdapter(child: _buildPastServices()),
                        ],
                      ),
                    ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.secondaryColor),
          ),
          SizedBox(height: AppTheme.mediumSpacing),
          Text(
            'Loading...',
            style:
                AppTheme.textTheme.titleMedium?.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Container(
        padding: EdgeInsets.all(AppTheme.mediumSpacing),
        decoration: AppTheme.glassmorphismDecoration,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline,
                color: AppTheme.errorColor, size: AppTheme.largeIconSize),
            SizedBox(height: AppTheme.mediumSpacing),
            Text(
              'Oops! Something went wrong.',
              style: AppTheme.textTheme.titleLarge
                  ?.copyWith(color: AppTheme.errorColor),
            ),
            SizedBox(height: AppTheme.smallSpacing),
            Text(
              errorMessage,
              style: AppTheme.textTheme.bodyMedium
                  ?.copyWith(color: AppTheme.textColorLight),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: AppTheme.mediumSpacing),
            ElevatedButton(
              onPressed: fetchData,
              child: Text('Try Again'),
              style: AppTheme.elevatedButtonTheme.style,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      backgroundColor: Colors.transparent,
      floating: true,
      title: Text(
        AppTheme.appName,
        style: AppTheme.textTheme.headlineMedium?.copyWith(color: Colors.white),
      ),
      actions: [
        IconButton(
          icon: Icon(Icons.notifications_outlined,
              color: Colors.white, size: AppTheme.mediumIconSize),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => NotificationsPage(),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildHeroSection() {
    return Container(
      padding: EdgeInsets.all(AppTheme.largeSpacing),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: AppTheme.smallSpacing),
          Text(
            AppTheme.appTagline,
            style: AppTheme.textTheme.titleMedium
                ?.copyWith(color: Colors.white.withAlpha((0.7 * 255).toInt())),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    return Container(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CategoryPage(
                  userId: widget.userId,
                  categoryId: categories[index].categoryId!,
                ),
              ),
            ),
            child: Container(
              width: 100,
              margin: EdgeInsets.symmetric(horizontal: AppTheme.smallSpacing),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color:
                          AppTheme.surfaceColor.withAlpha((0.25 * 255).toInt()),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Center(
                      child: Text(
                        categories[index].name.substring(0, 1).toUpperCase(),
                        style: AppTheme.textTheme.headlineSmall
                            ?.copyWith(color: AppTheme.secondaryColor),
                      ),
                    ),
                  ),
                  SizedBox(height: AppTheme.smallSpacing),
                  Text(
                    categories[index].name,
                    style: AppTheme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withAlpha((0.9 * 255).toInt())),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPopularServices() {
    return Container(
      padding: EdgeInsets.all(AppTheme.largeSpacing),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Popular Services',
            style:
                AppTheme.textTheme.headlineSmall?.copyWith(color: Colors.white),
          ),
          SizedBox(height: AppTheme.mediumSpacing),
          GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppTheme.mediumSpacing,
              mainAxisSpacing: AppTheme.mediumSpacing,
              childAspectRatio: 0.75,
            ),
            itemCount: popularServices.length,
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              final service = popularServices[index];

              return FutureBuilder<double>(
                future:
                    fetchAverageRating(service.serviceId!), // Fetch rating here
                builder: (context, snapshot) {
                  double averageRating = 0.0;
                  String ratingText = 'No ratings';
                  if (snapshot.connectionState == ConnectionState.done) {
                    if (snapshot.hasData) {
                      averageRating = snapshot.data!;
                      ratingText = '${averageRating.toStringAsFixed(1)} ★';
                    } else if (snapshot.hasError) {
                      ratingText = '0.0';
                    }
                  }

                  return GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ServiceDetailsPage(
                          serviceId: service.serviceId!,
                          userId: widget.userId,
                        ),
                      ),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppTheme
                            .mediumBorderRadius), // Circular border for the container
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.vertical(
                                top: Radius.circular(
                                    AppTheme.mediumBorderRadius)),
                            child: Image.network(
                              '${Config.apiUrl}/${service.imageUrl}',
                              height: 160,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  height: 80,
                                  color: AppTheme.surfaceColor,
                                  child: Center(
                                    child: Text(
                                      'No Image Available',
                                      style: AppTheme.textTheme.bodySmall
                                          ?.copyWith(color: Colors.white),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.all(AppTheme.mediumSpacing),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    service.name,
                                    style: AppTheme.textTheme.titleMedium
                                        ?.copyWith(
                                      color: AppTheme.primaryColor,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '₹${service.price.toStringAsFixed(2)}',
                                        style: AppTheme.textTheme.titleSmall
                                            ?.copyWith(
                                                color: AppTheme.secondaryColor),
                                      ),
                                      Text(
                                        ratingText,
                                        style: AppTheme.textTheme.bodySmall
                                            ?.copyWith(color: Colors.amber),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPastServices() {
    return Container(
      padding: EdgeInsets.all(AppTheme.largeSpacing),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Past Services',
            style:
                AppTheme.textTheme.headlineSmall?.copyWith(color: Colors.white),
          ),
          SizedBox(height: AppTheme.mediumSpacing),
          // Check if pastServices is empty
          pastServices.isEmpty
              ? Center(
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      'No past services yet',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 16,
                      ),
                    ),
                  ),
                )
              : Column(
                  children: pastServices.map((service) {
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              '${Config.apiUrl}/${service.imageUrl}',
                              width: 70,
                              height: 70,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: 50,
                                  height: 50,
                                  color: AppTheme.surfaceColor,
                                  child: Center(
                                    child: Icon(
                                      Icons.image_not_supported,
                                      color: Colors.white,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          SizedBox(width: AppTheme.mediumSpacing),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  service.name,
                                  style: TextStyle(
                                      fontSize: 16, color: Colors.white),
                                ),
                                Text(
                                  service.description ??
                                      'Service description not available',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color:
                                          Colors.white.withValues(alpha: 0.7)),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '₹${service.price.toStringAsFixed(2)}',
                            style: TextStyle(fontSize: 16, color: Colors.white),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
        ],
      ),
    );
  }
}
