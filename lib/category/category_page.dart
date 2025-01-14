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

  Widget _buildServiceImage(String? imageUrl) {
    return imageUrl != null
        ? Image.network(
            '${Config.apiUrl}/${imageUrl}',
            width: 130,
            height: 150, // Increased the height
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return _buildPlaceholderImage();
            },
          )
        : _buildPlaceholderImage();
  }

  Widget _buildPlaceholderImage() {
    return Container(
      width: 150,
      height: 150,
      decoration: BoxDecoration(
        color: AppTheme.secondaryColor,
        borderRadius: BorderRadius.circular(AppTheme.smallBorderRadius),
      ),
      child: Icon(
        Icons.miscellaneous_services,
        color: AppTheme.primaryColor,
        size: AppTheme.mediumIconSize,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    fetchCategoryAndServices();
  }

  @override
  Widget build(BuildContext context) {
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
                          child: ListView.builder(
                            itemCount: services.length,
                            itemBuilder: (context, index) {
                              final service = services[index];
                              return Card(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: AppTheme.mediumSpacing,
                                  vertical: AppTheme.smallSpacing,
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.all(
                                      AppTheme.mediumSpacing),
                                  leading: ClipRRect(
                                    borderRadius: BorderRadius.circular(
                                        AppTheme.smallBorderRadius),
                                    child: _buildServiceImage(service.imageUrl),
                                  ),
                                  title: Text(service.name,
                                      style: AppTheme.textTheme.titleMedium),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(
                                          height: AppTheme.smallSpacing),
                                      Text(
                                        '₹${service.price.toStringAsFixed(2)}', // Using ₹ symbol
                                        style: AppTheme.textTheme.titleSmall
                                            ?.copyWith(
                                          color: AppTheme.accentColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      if (service.description != null &&
                                          service.description!.isNotEmpty)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                              top: AppTheme.smallSpacing),
                                          child: Text(
                                            service.description!,
                                            style:
                                                AppTheme.textTheme.bodyMedium,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                    ],
                                  ),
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
