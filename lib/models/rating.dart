import 'package:cloud_firestore/cloud_firestore.dart';

class Rating {
  final String id;
  final String requestId;
  final String userId;
  final String workerId;
  final String? coworkerId;
  final String userName;
  final String workerName;
  final double rating;
  final String? comment;
  final DateTime createdAt;

  Rating({
    required this.id,
    required this.requestId,
    required this.userId,
    required this.workerId,
    this.coworkerId,
    required this.userName,
    required this.workerName,
    required this.rating,
    this.comment,
    required this.createdAt,
  });

  factory Rating.fromJson(Map<String, dynamic> json) {
    DateTime created;
    if (json['created_at'] == null) {
      created = DateTime.now();
    } else if (json['created_at'] is Timestamp) {
      created = (json['created_at'] as Timestamp).toDate();
    } else if (json['created_at'] is DateTime) {
      created = json['created_at'] as DateTime;
    } else if (json['created_at'] is String) {
      try {
        created = DateTime.parse(json['created_at'] as String);
      } catch (_) {
        created = DateTime.now();
      }
    } else {
      created = DateTime.now();
    }

    return Rating(
      id: json['id']?.toString() ?? '',
      requestId: json['request']?.toString() ??
          json['request_id']?.toString() ??
          '',
      userId: json['user']?.toString() ?? json['user_id']?.toString() ?? '',
      workerId:
          json['worker']?.toString() ?? json['worker_id']?.toString() ?? '',
      coworkerId:
          json['coworker']?.toString() ?? json['coworker_id']?.toString(),
      userName: (json['user_name'] ?? '').toString(),
      workerName: (json['worker_name'] ?? '').toString(),
      rating: ((json['rating'] ?? json['score'] ?? 0.0) as num).toDouble(),
      comment: json['comment']?.toString(),
      createdAt: created,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'request': requestId,
      'user': userId,
      'worker': workerId,
      'coworker': coworkerId,
      'rating': rating,
      'comment': comment,
    };
  }
}
