import 'ServiceProvider.dart';

class Service {
  final int? serviceId;
  final int categoryId;
  final String name;
  final String? description;
  final String? longDescription;
  final double price;
  final String? imageUrl;
  final int? duration;
  final DateTime? createdAt;
  final List<String> features;
  final List<ServiceProvider> providers;
  final double rating;

  Service({
    this.serviceId,
    required this.categoryId,
    required this.name,
    this.description,
    this.longDescription,
    required this.price,
    this.imageUrl,
    this.duration,
    this.createdAt,
    required this.features,
    this.providers = const [],
    this.rating = 0.0,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      serviceId: json['serviceId'] as int?,
      categoryId: json['categoryId'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      longDescription: json['longDescription'] as String?,
      price: json['price'] is int
          ? (json['price'] as int).toDouble()
          : (json['price'] as double? ?? 0.0),
      imageUrl: json['imageUrl'] as String?,
      duration: json['duration'] as int?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
          : null,
      features: json['features'] is List
          ? List<String>.from(json['features'] as List)
          : (json['features'] != null ? [json['features'] as String] : []),
      providers: (json['providers'] as List<dynamic>? ?? [])
          .map((providerJson) => ServiceProvider.fromJson(providerJson))
          .toList(),
      rating: json['rating'] is int
          ? (json['rating'] as int).toDouble()
          : (json['rating'] as double? ?? 0.0),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'serviceId': serviceId,
      'categoryId': categoryId,
      'name': name,
      'description': description,
      'longDescription': longDescription,
      'price': price,
      'imageUrl': imageUrl,
      'duration': duration,
      'createdAt': createdAt?.toIso8601String(),
      'features': features,
      'providers': providers.map((provider) => provider.toJson()).toList(),
      'rating': rating,
    };
  }
}
