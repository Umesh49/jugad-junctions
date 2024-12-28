import 'Address.dart';

class User {
  final int? userId;
  final String name;
  final String email;
  final String? phone;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? imageUrl;
  final List<Address> addresses;

  User({
    this.userId,
    required this.name,
    required this.email,
    this.phone,
    this.createdAt,
    this.updatedAt,
    this.imageUrl,
    this.addresses = const [],
  });

  factory User.fromJson(Map<String, dynamic> json) {
    var addressList = json['addresses'] as List<dynamic>?;
    List<Address> addresses = addressList != null
        ? addressList.map((address) => Address.fromJson(address)).toList()
        : [];

    return User(
      userId: json['userId'] as int?,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      imageUrl: json['imageUrl'] as String?,
      addresses: addresses,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'name': name,
      'email': email,
      'phone': phone,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'imageUrl': imageUrl,
      'addresses': addresses.map((address) => address.toJson()).toList(),
    };
  }

  User copyWith({
    int? userId,
    String? name,
    String? email,
    String? phone,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? imageUrl,
    List<Address>? addresses,
  }) {
    return User(
      userId: userId ?? this.userId,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      imageUrl: imageUrl ?? this.imageUrl,
      addresses: addresses ?? this.addresses,
    );
  }
}
