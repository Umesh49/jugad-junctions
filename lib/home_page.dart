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
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final screenHeight = mediaQuery.size.height;
    final isSmallScreen = screenWidth < 360;
    final paddingValue = screenWidth * 0.04;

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
              ? Center(child: CircularProgressIndicator())
              : errorMessage.isNotEmpty
                  ? Center(
                      child: Text(errorMessage,
                          style: TextStyle(color: Colors.white)))
                  : RefreshIndicator(
                      onRefresh: fetchData,
                      child: CustomScrollView(
                        slivers: [
                          _buildAppBar(),
                          SliverToBoxAdapter(
                              child: _buildHeroSection(paddingValue)),
                          SliverToBoxAdapter(
                              child: _buildCategories(screenWidth)),
                          SliverToBoxAdapter(
                              child: _buildPopularServices(
                                  screenWidth, isSmallScreen, paddingValue)),
                          SliverToBoxAdapter(
                              child: _buildPastServices(
                                  screenWidth, paddingValue)),
                        ],
                      ),
                    ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      title: Text('Home', style: TextStyle(color: Colors.white)),
      actions: [
        IconButton(
          icon: Icon(Icons.notifications, color: Colors.white),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => NotificationsPage()),
            );
          },
        ),
      ],
    );
  }

  Widget _buildHeroSection(double padding) {
    return Container(
      padding: EdgeInsets.all(padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: padding * 0.5),
          Text(
            AppTheme.appTagline,
            style: AppTheme.textTheme.titleMedium
                ?.copyWith(color: Colors.white.withAlpha((0.7 * 255).toInt())),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories(double screenWidth) {
    final itemWidth = screenWidth * 0.25;
    final itemHeight = itemWidth * 1.2;

    return Container(
      height: itemHeight,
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
              width: itemWidth,
              margin: EdgeInsets.symmetric(horizontal: screenWidth * 0.02),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: itemWidth * 0.6,
                    height: itemWidth * 0.6,
                    decoration: BoxDecoration(
                      color:
                          AppTheme.surfaceColor.withAlpha((0.25 * 255).toInt()),
                      borderRadius: BorderRadius.circular(itemWidth * 0.3),
                    ),
                    child: Center(
                      child: Text(
                        categories[index].name.substring(0, 1).toUpperCase(),
                        style: AppTheme.textTheme.headlineSmall
                            ?.copyWith(color: AppTheme.secondaryColor),
                      ),
                    ),
                  ),
                  SizedBox(height: itemWidth * 0.1),
                  Text(
                    categories[index].name,
                    style: AppTheme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withAlpha((0.9 * 255).toInt()),
                      fontSize: itemWidth * 0.14,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1, // Limit text to 1 line
                    overflow: TextOverflow.ellipsis, // Show ... for overflow
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPopularServices(
      double screenWidth, bool isSmallScreen, double padding) {
    final crossAxisCount = screenWidth < 600 ? 2 : 3;
    final aspectRatio = isSmallScreen ? 0.65 : 0.75;

    return Container(
      padding: EdgeInsets.all(padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Popular Services',
            style:
                AppTheme.textTheme.headlineSmall?.copyWith(color: Colors.white),
          ),
          SizedBox(height: padding),
          GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: padding * 0.8,
              mainAxisSpacing: padding * 0.8,
              childAspectRatio: aspectRatio,
            ),
            itemCount: popularServices.length,
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              final service = popularServices[index];
              return _buildServiceCard(service, context, screenWidth);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildServiceCard(
      Service service, BuildContext context, double screenWidth) {
    return FutureBuilder<double>(
      future: fetchAverageRating(service.serviceId!),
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
              borderRadius: BorderRadius.circular(AppTheme.mediumBorderRadius),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppTheme.mediumBorderRadius),
                  ),
                  child: AspectRatio(
                    aspectRatio: 16 / 15,
                    child: Image.network(
                      '${Config.apiUrl}/${service.imageUrl}',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: AppTheme.surfaceColor,
                          child: Center(
                            child: Text(
                              'No Image',
                              style: AppTheme.textTheme.bodySmall
                                  ?.copyWith(color: Colors.white),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(screenWidth * 0.02),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          service.name,
                          style: AppTheme.textTheme.titleMedium?.copyWith(
                            color: AppTheme.primaryColor,
                            fontSize: screenWidth * 0.035,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '₹${service.price.toStringAsFixed(2)}',
                              style: AppTheme.textTheme.titleSmall?.copyWith(
                                color: AppTheme.secondaryColor,
                                fontSize: screenWidth * 0.032,
                              ),
                            ),
                            Text(
                              ratingText,
                              style: AppTheme.textTheme.bodySmall?.copyWith(
                                color: Colors.amber,
                                fontSize: screenWidth * 0.03,
                              ),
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
  }

  Widget _buildPastServices(double screenWidth, double padding) {
    return Container(
      padding: EdgeInsets.all(padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Past Services',
            style:
                AppTheme.textTheme.headlineSmall?.copyWith(color: Colors.white),
          ),
          SizedBox(height: padding),
          pastServices.isEmpty
              ? Center(
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: padding),
                    child: Text(
                      'No past services yet',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: screenWidth * 0.04,
                      ),
                    ),
                  ),
                )
              : Column(
                  children: pastServices.map((service) {
                    return _buildPastServiceItem(service, screenWidth, padding);
                  }).toList(),
                ),
        ],
      ),
    );
  }

  Widget _buildPastServiceItem(
      Service service, double screenWidth, double padding) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: padding * 0.5),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(padding),
            child: Image.network(
              '${Config.apiUrl}/${service.imageUrl}',
              width: screenWidth * 0.2,
              height: screenWidth * 0.2,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: screenWidth * 0.2,
                  height: screenWidth * 0.2,
                  color: AppTheme.surfaceColor,
                  child: Icon(
                    Icons.image_not_supported,
                    color: Colors.white,
                    size: screenWidth * 0.08,
                  ),
                );
              },
            ),
          ),
          SizedBox(width: padding),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.name,
                  style: TextStyle(
                    fontSize: screenWidth * 0.04,
                    color: Colors.white,
                  ),
                ),
                Text(
                  service.description ?? 'Service description not available',
                  style: TextStyle(
                    fontSize: screenWidth * 0.035,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          Text(
            '₹${service.price.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: screenWidth * 0.04,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
