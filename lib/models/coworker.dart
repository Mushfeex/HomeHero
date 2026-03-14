import 'package:cloud_firestore/cloud_firestore.dart';

class CoWorker {
  final String id;
  final String userId;
  final String workerId;
  final String name;
  final String email;
  final String phone;
  final String? profileImage;
  final bool isActive;
  final double rating;
  final DateTime createdAt;

  CoWorker({
    required this.id,
    required this.userId,
    required this.workerId,
    required this.name,
    required this.email,
    required this.phone,
    this.profileImage,
    this.isActive = true,
    this.rating = 0.0,
    required this.createdAt,
  });

  factory CoWorker.fromJson(Map<String, dynamic> json) {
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
    return CoWorker(
      id: json['id']?.toString() ?? '',
      userId: json['user']?.toString() ?? json['user_id']?.toString() ?? '',
      workerId: json['worker']?.toString() ?? json['worker_id']?.toString() ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      profileImage: json['profile_image'],
      isActive: json['is_active'] ?? true,
      rating: (json['rating'] ?? 0.0).toDouble(),
      createdAt: created,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user': userId,
      'worker': workerId,
      'name': name,
      'email': email,
      'phone': phone,
      'profile_image': profileImage,
      'is_active': isActive,
    };
  }
}
