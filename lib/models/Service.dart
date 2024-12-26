import 'ServiceProvider.dart';

class Service {
  final int? serviceId;
  final int categoryId;
  final String name;
  final String? description;
  final double price;
  final String? imageUrl;
  final int? duration;
  final DateTime? createdAt;
  final List<String> features;
  final List<ServiceProvider> providers;

  Service({
    this.serviceId,
    required this.categoryId,
    required this.name,
    this.description,
    required this.price,
    this.imageUrl,
    this.duration,
    this.createdAt,
    required this.features,
    this.providers = const [],
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      serviceId: json['serviceId'] as int?,
      categoryId: json['categoryId'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      price: json['price'] is int
          ? (json['price'] as int).toDouble()
          : json['price'] as double,
      imageUrl: json['imageUrl'] as String?,
      duration: json['duration'] as int?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      features: json['features'] != null
          ? List<String>.from(json['features'] as List)
          : [],
      providers: json['providers'] != null
          ? (json['providers'] as List)
              .map((providerJson) => ServiceProvider.fromJson(
                  providerJson as Map<String, dynamic>))
              .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'serviceId': serviceId,
      'categoryId': categoryId,
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'duration': duration,
      'createdAt': createdAt?.toIso8601String(),
      'features': features,
      'providers': providers.map((provider) => provider.toJson()).toList(),
    };
  }
}
