import 'package:cloud_firestore/cloud_firestore.dart';

class Feedback {
  final String id;
  final String userId;
  final String? workerId;
  final String subject;
  final String message;
  final String? response;
  final DateTime createdAt;

  Feedback({
    required this.id,
    required this.userId,
    this.workerId,
    required this.subject,
    required this.message,
    this.response,
    required this.createdAt,
  });

  factory Feedback.fromJson(Map<String, dynamic> json) {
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
    return Feedback(
      id: json['id']?.toString() ?? '',
      userId: json['user']?.toString() ?? json['user_id']?.toString() ?? '',
      workerId: json['worker']?.toString() ?? json['worker_id']?.toString(),
      subject: json['subject'] ?? '',
      message: json['message'] ?? '',
      response: json['response'],
      createdAt: created,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user': userId,
      'worker': workerId,
      'subject': subject,
      'message': message,
    };
  }
}
