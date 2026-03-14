import 'package:cloud_firestore/cloud_firestore.dart';

class User {
  final String id;
  final String username;
  final String email;
  final String phone;
  final String address;
  final String role;
  final String? profileImage;
  final int creditPoints;
  final bool isActive;
  final DateTime createdAt;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.phone,
    required this.address,
    required this.role,
    this.profileImage,
    this.creditPoints = 0,
    this.isActive = true,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    DateTime created;
    if (json['created_at'] == null) {
      created = DateTime.now();
    } else if (json['created_at'] is Timestamp) {
      created = (json['created_at'] as Timestamp).toDate();
    } else if (json['created_at'] is DateTime) {
      created = json['created_at'];
    } else if (json['created_at'] is String) {
      try {
        created = DateTime.parse(json['created_at']);
      } catch (e) {
        created = DateTime.now();
      }
    } else {
      created = DateTime.now();
    }
    return User(
      id: json['id']?.toString() ?? '',
      username: json['username'] ?? json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
      role: json['role'] ?? 'user',
      profileImage: json['profile_image'],
      creditPoints: json['credit_points'] ?? 0,
      isActive: json['is_active'] ?? true,
      createdAt: created,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'phone': phone,
      'address': address,
      'role': role,
      'profile_image': profileImage,
      'credit_points': creditPoints,
      'is_active': isActive,
    };
  }
}
