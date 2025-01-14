import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/Service.dart';
import '../service_details_page.dart';
import '../theme/theme.dart';

class CategoryPage extends StatefulWidget {
  final int userId;
  final int categoryId;

  const CategoryPage({
    Key? key,
    required this.userId,
    required this.categoryId,
  }) : super(key: key);

  @override
  _CategoryPageState createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  String categoryName = 'Loading...';
  String categoryDescription = '';
  List<Service> services = [];
  bool isLoading = true;
  String errorMessage = '';

  Future<void> fetchCategoryAndServices() async {
    try {
      final response = await http
          .get(Uri.parse('${Config.apiUrl}/categories/${widget.categoryId}'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (mounted) {
          setState(() {
            categoryName = data['name'] ?? 'Unknown Category';
            categoryDescription = data['description'] ?? '';
            services = (data['services'] as List)
                .map((service) => Service.fromJson(service))
                .toList();
            isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            errorMessage = 'Failed to load category and services';
            isLoading = false;
          });
        }
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          errorMessage = 'Error: $error';
          isLoading = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    fetchCategoryAndServices();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final imageHeight = screenWidth < 600 ? 120.0 : 150.0;
    final textSize = screenWidth < 600 ? 14.0 : 16.0;

    return Scaffold(
      appBar: AppBar(
        foregroundColor: Colors.white,
        title: Text(
          categoryName,
          style: AppTheme.textTheme.titleLarge?.copyWith(color: Colors.white),
        ),
        backgroundColor: AppTheme.primaryColor,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage.isNotEmpty
              ? Center(
                  child: Text(
                    errorMessage,
                    style: AppTheme.textTheme.bodyLarge
                        ?.copyWith(color: AppTheme.errorColor),
                  ),
                )
              : services.isEmpty
                  ? Center(
                      child: Text(
                        'No services available in this category.',
                        style: AppTheme.textTheme.bodyLarge
                            ?.copyWith(color: AppTheme.textColorLight),
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (categoryDescription.isNotEmpty)
                          Padding(
                            padding:
                                const EdgeInsets.all(AppTheme.mediumSpacing),
                            child: Text(
                              categoryDescription,
                              style: AppTheme.textTheme.bodyLarge,
                            ),
                          ),
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final crossAxisCount = constraints.maxWidth < 600
                                  ? 1
                                  : constraints.maxWidth < 900
                                      ? 2
                                      : 3;
                              return GridView.builder(
                                padding: const EdgeInsets.all(
                                    AppTheme.mediumSpacing),
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: crossAxisCount,
                                  crossAxisSpacing: AppTheme.mediumSpacing,
                                  mainAxisSpacing: AppTheme.mediumSpacing,
                                  childAspectRatio: 3 / 2,
                                ),
                                itemCount: services.length,
                                itemBuilder: (context, index) {
                                  final service = services[index];
                                  return GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              ServiceDetailsPage(
                                            serviceId: service.serviceId!,
                                            userId: widget.userId,
                                          ),
                                        ),
                                      );
                                    },
                                    child: Card(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                            AppTheme.smallBorderRadius),
                                      ),
                                      elevation: 4,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          ClipRRect(
                                            borderRadius:
                                                const BorderRadius.only(
                                              topLeft: Radius.circular(
                                                  AppTheme.smallBorderRadius),
                                              topRight: Radius.circular(
                                                  AppTheme.smallBorderRadius),
                                            ),
                                            child: _buildServiceImage(
                                                service.imageUrl, imageHeight),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.all(
                                                AppTheme.smallSpacing),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  service.name,
                                                  style: AppTheme
                                                      .textTheme.titleMedium,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                SizedBox(height: 4),
                                                Text(
                                                  '₹${service.price.toStringAsFixed(2)}',
                                                  style: AppTheme
                                                      .textTheme.bodyLarge
                                                      ?.copyWith(
                                                    color: AppTheme.accentColor,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: textSize,
                                                  ),
                                                ),
                                              ],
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
                        ),
                      ],
                    ),
    );
  }

  Widget _buildServiceImage(String? imageUrl, double height) {
    return imageUrl != null
        ? Image.network(
            '${Config.apiUrl}/${imageUrl}',
            width: double.infinity,
            height: height,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return _buildPlaceholderImage(height);
            },
          )
        : _buildPlaceholderImage(height);
  }

  Widget _buildPlaceholderImage(double height) {
    return Container(
      width: double.infinity,
      height: height,
      color: AppTheme.secondaryColor,
      child: Icon(
        Icons.miscellaneous_services,
        color: AppTheme.primaryColor,
        size: AppTheme.mediumIconSize,
      ),
    );
  }
}
