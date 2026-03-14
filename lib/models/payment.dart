class Payment {
  final int id;
  final int requestId;
  final int userId;
  final int workerId;
  final int? coworkerId;
  final double amount;
  final String status;
  final String method;
  final String? transactionId;
  final DateTime? paidAt;
  final DateTime createdAt;

  Payment({
    required this.id,
    required this.requestId,
    required this.userId,
    required this.workerId,
    this.coworkerId,
    required this.amount,
    required this.status,
    required this.method,
    this.transactionId,
    this.paidAt,
    required this.createdAt,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'] ?? 0,
      requestId: json['request'] ?? json['request_id'] ?? 0,
      userId: json['user'] ?? json['user_id'] ?? 0,
      workerId: json['worker'] ?? json['worker_id'] ?? 0,
      coworkerId: json['coworker'] ?? json['coworker_id'],
      amount: (json['amount'] ?? 0.0).toDouble(),
      status: json['status'] ?? 'pending',
      method: json['method'] ?? 'online',
      transactionId: json['transaction_id'],
      paidAt: json['paid_at'] != null ? DateTime.parse(json['paid_at']) : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'request': requestId,
      'user': userId,
      'worker': workerId,
      'coworker': coworkerId,
      'amount': amount,
      'status': status,
      'method': method,
      'transaction_id': transactionId,
    };
  }
}
