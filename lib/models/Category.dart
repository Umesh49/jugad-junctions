import 'Service.dart';

class Category {
  final int? categoryId;
  final String name;
  final String? description;
  final String? icon;
  final DateTime? createdAt;
  final List<Service> services;

  Category({
    this.categoryId,
    required this.name,
    this.description,
    this.icon,
    this.createdAt,
    this.services = const [],
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    var servicesList = json['services'] as List<dynamic>?;
    List<Service> services = servicesList != null
        ? servicesList.map((service) => Service.fromJson(service)).toList()
        : [];

    return Category(
      categoryId: json['categoryId'],
      name: json['name'],
      description: json['description'],
      icon: json['icon'],
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      services: services,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'categoryId': categoryId,
      'name': name,
      'description': description,
      'icon': icon,
      'createdAt': createdAt?.toIso8601String(),
      'services': services.map((service) => service.toJson()).toList(),
    };
  }
}
