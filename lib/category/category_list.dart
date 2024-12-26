import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/Category.dart';
import '../theme/theme.dart';
import 'category_page.dart';

class CategoryList extends StatefulWidget {
  final int userId;

  const CategoryList({Key? key, required this.userId}) : super(key: key);

  @override
  _CategoryListState createState() => _CategoryListState();
}

class _CategoryListState extends State<CategoryList> {
  List<Category> categories = [];
  bool isLoading = true;
  String errorMessage = '';

  // Fetch categories from the API
  Future<void> fetchCategories() async {
    try {
      final response = await http.get(Uri.parse('${Config.apiUrl}/categories'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          categories = data.map((json) => Category.fromJson(json)).toList();
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'Failed to load categories: ${response.reasonPhrase}';
          isLoading = false;
        });
      }
    } catch (error) {
      setState(() {
        errorMessage = 'Error: $error';
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    fetchCategories();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage.isNotEmpty) {
      return Center(
        child: Text(
          errorMessage,
          style: AppTheme.textTheme.bodyLarge?.copyWith(
            color: AppTheme.errorColor,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        foregroundColor: Colors.white,
        title: const Text('Categories'),
        backgroundColor: AppTheme.primaryColor,
        elevation: 1.0, // Subtle AppBar shadow
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppTheme.mediumSpacing),
        child: GridView.builder(
          padding: const EdgeInsets.symmetric(vertical: AppTheme.mediumSpacing),
          itemCount: categories.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: AppTheme.mediumSpacing,
            mainAxisSpacing: AppTheme.mediumSpacing,
            childAspectRatio: 1,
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
                        userId: widget.userId,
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
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    category.icon != null && category.icon!.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12.0),
                            child: Image.network(
                              category.icon!,
                              height: 60.0,
                              width: 60.0,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Image.asset(
                                  'assets/images/default.jpg',
                                  height: 60.0,
                                  width: 60.0,
                                  fit: BoxFit.cover,
                                );
                              },
                            ),
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(12.0),
                            child: Image.asset(
                              'assets/images/default.jpg',
                              height: 60.0,
                              width: 60.0,
                              fit: BoxFit.cover,
                            ),
                          ),
                    const SizedBox(height: AppTheme.smallSpacing),
                    Text(
                      category.name,
                      style: AppTheme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
