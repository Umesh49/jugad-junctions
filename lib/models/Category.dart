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
    // Safely check and cast the services list
    var servicesList = json['services'];
    List<Service> services = [];

    if (servicesList is List) {
      services = servicesList.map((service) {
        return Service.fromJson(service as Map<String, dynamic>);
      }).toList();
    }

    return Category(
      categoryId: json['categoryId'] as int?,
      name: json['name'] as String,
      description: json['description'] as String?,
      icon: json['icon'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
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
