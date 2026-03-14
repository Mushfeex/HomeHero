import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firebase_service.dart';

class AssignCoWorkerScreen extends StatefulWidget {
  const AssignCoWorkerScreen({super.key});

  @override
  State<AssignCoWorkerScreen> createState() => _AssignCoWorkerScreenState();
}

class _AssignCoWorkerScreenState extends State<AssignCoWorkerScreen> {
  List<dynamic> _requests = [];
  List<dynamic> _coworkers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      
      final requestsData = await FirebaseService.getWorkerRequests(token);
      final coworkersData = await FirebaseService.getCoWorkers(token);

      setState(() {
        _requests = requestsData;
        _coworkers = coworkersData;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _assignWork(String requestId, String coworkerId, String coworkerEmail) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      
      await FirebaseService.assignCoWorker(token, requestId, coworkerId, coworkerEmail);
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Assigned Successfully"), backgroundColor: Colors.green),
      );
      _loadData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Assign Co-Workers"),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _requests.isEmpty
              ? const Center(child: Text('No requests to assign'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _requests.length,
                  itemBuilder: (context, index) {
                    final request = _requests[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              request['service_name'] ?? 'Service',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(height: 8),
                            Text('Status: ${request['status'] ?? 'pending'}'),
                            const SizedBox(height: 12),
                            if (_coworkers.isEmpty)
                              const Text('No coworkers available')
                            else
                              DropdownButtonFormField<String>(
                                decoration: const InputDecoration(
                                  labelText: 'Select Co-Worker',
                                  border: OutlineInputBorder(),
                                ),
                                items: _coworkers.map<DropdownMenuItem<String>>((co) {
                                  return DropdownMenuItem<String>(
                                    value: co['email'] as String?,
                                    child: Text(co['name'] ?? co['email'] ?? 'Unknown'),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    final coworker = _coworkers.firstWhere(
                                      (c) => c['email'] == value,
                                      orElse: () => {},
                                    );
                                    _assignWork(
                                      request['id'],
                                      coworker['id'] ?? '',
                                      value,
                                    );
                                  }
                                },
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
