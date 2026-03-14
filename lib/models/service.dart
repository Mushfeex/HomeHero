import 'package:flutter/material.dart';

class Service {
  final String id;
  final String? workerId;
  final String name;
  final String description;
  final String category;
  final double price;
  final IconData icon;
  final String? imageUrl;
  final bool isAvailable;
  final int durationMinutes;
  final DateTime createdAt;

  Service({
    required this.id,
    this.workerId,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.icon,
    this.imageUrl,
    this.isAvailable = true,
    this.durationMinutes = 60,
    required this.createdAt,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    final category = (json['category'] ?? 'general').toString().toLowerCase();
    
    IconData resolvedIcon;
    final map = {
      'plumbing': Icons.plumbing,
      'electrical': Icons.electrical_services,
      'cleaning': Icons.cleaning_services,
      'carpentry': Icons.carpenter,
      'painting': Icons.format_paint,
      'gardening': Icons.grass,
      'ac repair': Icons.ac_unit,
      'ac_repair': Icons.ac_unit,
    };
    resolvedIcon = map[category] ?? Icons.help;

    return Service(
      id: json['id']?.toString() ?? '',
      workerId: json['worker']?.toString() ?? json['worker_id']?.toString(),
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? 'general',
      price: (json['price'] ?? 0.0).toDouble(),
      icon: resolvedIcon,
      imageUrl: json['image_url'],
      isAvailable: json['is_available'] ?? true,
      durationMinutes: json['duration_minutes'] ?? 60,
      createdAt: json['created_at'] != null
          ? (json['created_at'] is String
              ? DateTime.parse(json['created_at'])
              : json['created_at'].toDate())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'worker': workerId,
      'name': name,
      'description': description,
      'category': category,
      'price': price,
      'image_url': imageUrl,
      'is_available': isAvailable,
      'duration_minutes': durationMinutes,
    };
  }
}
