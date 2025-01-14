import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/Category.dart';
import '../theme/theme.dart';
import 'category_page.dart';

class CategoryList extends StatelessWidget {
  final int userId;

  const CategoryList({Key? key, required this.userId}) : super(key: key);

  Future<List<Category>> fetchCategories() async {
    try {
      final response = await http.get(Uri.parse('${Config.apiUrl}/categories'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Category.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load categories');
      }
    } catch (error) {
      throw Exception('Error: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = screenWidth > 600 ? 3 : 2;
    final childAspectRatio =
        screenWidth > 600 ? 1.0 : 0.75; // Adjusted for taller boxes

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        foregroundColor: Colors.white,
        title: const Text('Categories'),
        backgroundColor: AppTheme.primaryColor,
        elevation: 1.0,
      ),
      body: FutureBuilder<List<Category>>(
        future: fetchCategories(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                snapshot.error.toString(),
                style: AppTheme.textTheme.bodyLarge?.copyWith(
                  color: AppTheme.errorColor,
                ),
              ),
            );
          }

          final categories = snapshot.data ?? [];

          return Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: AppTheme.mediumSpacing),
            child: GridView.builder(
              padding:
                  const EdgeInsets.symmetric(vertical: AppTheme.mediumSpacing),
              itemCount: categories.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: AppTheme.mediumSpacing,
                mainAxisSpacing: AppTheme.mediumSpacing,
                childAspectRatio: childAspectRatio,
              ),
              itemBuilder: (context, index) {
                final category = categories[index];
                return GestureDetector(
                  onTap: () {
                    if (category.categoryId != null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CategoryPage(
                            userId: userId,
                            categoryId: category.categoryId!,
                          ),
                        ),
                      );
                    }
                  },
                  child: AnimatedContainer(
                    duration: AppTheme.mediumAnimationDuration,
                    curve: Curves.easeInOut,
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceColor,
                      borderRadius:
                          BorderRadius.circular(AppTheme.largeBorderRadius),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 12,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.smallSpacing),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12.0),
                            child: Image.network(
                              category.icon != null &&
                                      category.icon!.startsWith('http')
                                  ? category.icon!
                                  : '${Config.apiUrl}/${category.icon ?? 'service/default.jpg'}',
                              height: screenWidth > 600
                                  ? 160.0
                                  : 140.0, // Increased height
                              width: screenWidth > 600 ? 160.0 : 140.0,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Image.asset(
                                  'assets/images/default.jpg',
                                  height: screenWidth > 600
                                      ? 160.0
                                      : 140.0, // Increased height
                                  width: screenWidth > 600 ? 160.0 : 140.0,
                                  fit: BoxFit.cover,
                                );
                              },
                            ),
                          ),
                          const SizedBox(
                              height:
                                  AppTheme.mediumSpacing), // Added more spacing
                          Text(
                            category.name,
                            style: AppTheme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w500,
                              color: AppTheme.textColor,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
