import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firebase_service.dart';
import '../models/request.dart';

class UserHistoryScreen extends StatefulWidget {
  const UserHistoryScreen({super.key});

  @override
  State<UserHistoryScreen> createState() => _UserHistoryScreenState();
}

class _UserHistoryScreenState extends State<UserHistoryScreen> {
  List<dynamic> _requests = [];
  bool _isLoading = true;

  @override
  void initState() { super.initState(); _loadRequests(); }

  Future<void> _loadRequests() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final requests = await FirebaseService.getUserRequests(token);
      setState(() { _requests = requests; _isLoading = false; });
    } catch (e) { setState(() => _isLoading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Request History'), backgroundColor: Colors.blue.shade700, foregroundColor: Colors.white),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _requests.isEmpty
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.history, size: 64, color: Colors.grey.shade400), const SizedBox(height: 16), Text('No history yet', style: TextStyle(color: Colors.grey.shade600, fontSize: 16))]))
              : RefreshIndicator(
                  onRefresh: _loadRequests,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _requests.length,
                    itemBuilder: (context, index) {
                      final request = ServiceRequest.fromJson(_requests[index]);
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: request.status == 'completed' ? Colors.green.shade100 : Colors.orange.shade100, borderRadius: BorderRadius.circular(8)), child: Text(request.status.toUpperCase(), style: TextStyle(color: request.status == 'completed' ? Colors.green.shade700 : Colors.orange.shade700, fontWeight: FontWeight.bold, fontSize: 12))),
                                const Spacer(),
                                Text('₹${request.amount}', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade700)),
                              ]),
                              const SizedBox(height: 12),
                              Text(request.serviceName, style: const TextStyle(fontWeight: FontWeight.bold)),
                              Text('Worker: ${request.workerName}', style: TextStyle(color: Colors.grey.shade600)),
                              Text(_formatDate(request.createdAt), style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }

  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';
}
