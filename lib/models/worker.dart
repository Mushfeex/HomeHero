import 'package:cloud_firestore/cloud_firestore.dart';

class Worker {
  final String id;
  final String userId;
  final String name;
  final String email;
  final String phone;
  final String address;
  final String serviceType;
  final String? profileImage;
  final bool isVerified;
  final bool isBlocked;
  final double rating;
  final int totalJobs;
  final double latitude;
  final double longitude;
  final DateTime createdAt;

  Worker({
    required this.id,
    required this.userId,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.serviceType,
    this.profileImage,
    this.isVerified = false,
    this.isBlocked = false,
    this.rating = 0.0,
    this.totalJobs = 0,
    this.latitude = 0.0,
    this.longitude = 0.0,
    required this.createdAt,
  });

  factory Worker.fromJson(Map<String, dynamic> json) {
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
    return Worker(
      id: json['id']?.toString() ?? '',
      userId: json['user']?.toString() ?? json['user_id']?.toString() ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
      serviceType: json['service_type'] ?? '',
      profileImage: json['profile_image'],
      isVerified: json['is_verified'] ?? false,
      isBlocked: json['is_blocked'] ?? false,
      rating: (json['rating'] ?? 0.0).toDouble(),
      totalJobs: json['total_jobs'] ?? 0,
      latitude: (json['latitude'] ?? 0.0).toDouble(),
      longitude: (json['longitude'] ?? 0.0).toDouble(),
      createdAt: created,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user': userId,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'service_type': serviceType,
      'profile_image': profileImage,
      'is_verified': isVerified,
      'is_blocked': isBlocked,
      'rating': rating,
      'total_jobs': totalJobs,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
