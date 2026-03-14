import 'package:flutter/material.dart';
import '../models/request.dart';

class RequestCard extends StatelessWidget {
  final ServiceRequest request;

  const RequestCard({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(request.serviceName),
        subtitle: Text(
          "Worker: ${request.workerName}\nAddress: ${request.userAddress}",
        ),
        trailing: Text(
          request.status,
          style: TextStyle(
            color: request.status == "Completed"
                ? Colors.green
                : Colors.orange,
          ),
        ),
      ),
    );
  }
}
