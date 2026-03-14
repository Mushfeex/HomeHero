import '../models/request.dart';
import '../models/service.dart';

final List<ServiceRequest> userRequests = [];

void addRequest(Service service) {
  userRequests.add(
    ServiceRequest(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: '0',
      workerId: '0',
      serviceId: service.id,
      service: service,
      userName: '',
      userPhone: '',
      userAddress: '',
      workerName: 'Unassigned',
      serviceName: service.name,
      status: 'pending',
      amount: service.price,
      scheduledDate: DateTime.now(),
      createdAt: DateTime.now(),
    ),
  );
}
