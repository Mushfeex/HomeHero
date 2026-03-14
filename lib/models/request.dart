import 'service.dart';

class ServiceRequest {
  final String id;
  final String userId;
  final String workerId;
  final String? coworkerId;
  final String serviceId;
  final Service? service;
  final String userName;
  final String userPhone;
  final String userAddress;
  final String workerName;
  final String serviceName;
  final String status;
  final String? description;
  final double amount;
  final String paymentStatus;
  final String paymentMethod;
  final DateTime scheduledDate;
  final DateTime? completedAt;
  final DateTime createdAt;

  ServiceRequest({
    required this.id,
    required this.userId,
    required this.workerId,
    this.coworkerId,
    required this.serviceId,
    this.service,
    required this.userName,
    required this.userPhone,
    required this.userAddress,
    required this.workerName,
    required this.serviceName,
    required this.status,
    this.description,
    required this.amount,
    this.paymentStatus = 'pending',
    this.paymentMethod = 'online',
    required this.scheduledDate,
    this.completedAt,
    required this.createdAt,
  });

  factory ServiceRequest.fromJson(Map<String, dynamic> json) {
    return ServiceRequest(
      id: json['id']?.toString() ?? '',
      userId: json['user']?.toString() ?? json['user_id']?.toString() ?? '',
      workerId: json['worker']?.toString() ?? json['worker_id']?.toString() ?? '',
      coworkerId: json['coworker']?.toString() ?? json['coworker_id']?.toString(),
      serviceId: json['service']?.toString() ?? json['service_id']?.toString() ?? '',
      service: json['service'] != null ? Service.fromJson(json['service']) : null,
      userName: json['user_name'] ?? '',
      userPhone: json['user_phone'] ?? '',
      userAddress: json['user_address'] ?? '',
      workerName: json['worker_name'] ?? '',
      serviceName: json['service_name'] ?? json['service']?['name'] ?? '',
      status: json['status'] ?? 'pending',
      description: json['description'],
      amount: (json['amount'] ?? 0.0).toDouble(),
      paymentStatus: json['payment_status'] ?? 'pending',
      paymentMethod: json['payment_method'] ?? 'online',
      scheduledDate: json['scheduled_date'] != null
          ? (json['scheduled_date'] is String
              ? DateTime.parse(json['scheduled_date'])
              : json['scheduled_date'].toDate())
          : DateTime.now(),
      completedAt: json['completed_at'] != null
          ? (json['completed_at'] is String
              ? DateTime.parse(json['completed_at'])
              : json['completed_at'].toDate())
          : null,
      createdAt: json['created_at'] != null
          ? (json['created_at'] is String
              ? DateTime.parse(json['created_at'])
              : json['created_at'].toDate())
          : DateTime.now(),
    );
  }

  ServiceRequest copyWith({
    String? id,
    String? userId,
    String? workerId,
    String? coworkerId,
    String? serviceId,
    Service? service,
    String? userName,
    String? userPhone,
    String? userAddress,
    String? workerName,
    String? serviceName,
    String? status,
    String? description,
    double? amount,
    String? paymentStatus,
    String? paymentMethod,
    DateTime? scheduledDate,
    DateTime? completedAt,
    DateTime? createdAt,
  }) {
    return ServiceRequest(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      workerId: workerId ?? this.workerId,
      coworkerId: coworkerId ?? this.coworkerId,
      serviceId: serviceId ?? this.serviceId,
      service: service ?? this.service,
      userName: userName ?? this.userName,
      userPhone: userPhone ?? this.userPhone,
      userAddress: userAddress ?? this.userAddress,
      workerName: workerName ?? this.workerName,
      serviceName: serviceName ?? this.serviceName,
      status: status ?? this.status,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      completedAt: completedAt ?? this.completedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
