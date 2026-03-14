import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firebase_service.dart';
import 'user_rating_screen.dart';

class UserRequestsScreen extends StatefulWidget {
  const UserRequestsScreen({super.key});

  @override
  State<UserRequestsScreen> createState() => _UserRequestsScreenState();
}

class _UserRequestsScreenState extends State<UserRequestsScreen> {
  List<dynamic> _requests = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final requests = await FirebaseService.getUserRequests(token);
      setState(() {
        _requests = requests;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending': return Colors.orange;
      case 'accepted': return Colors.blue;
      case 'completed': return Colors.green;
      case 'cancelled': return Colors.red;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Requests'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _requests.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.assignment_outlined, size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      Text('No requests yet', style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _loadRequests,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Refresh'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadRequests,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _requests.length,
                    itemBuilder: (context, index) {
                      final request = _requests[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: _getStatusColor(request['status'] ?? 'pending').withAlpha((0.1 * 255).round()),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      (request['status'] ?? 'pending').toString().toUpperCase(),
                                      style: TextStyle(
                                        color: _getStatusColor(request['status'] ?? 'pending'),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    '\$${request['amount'] ?? 50}',
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.blue.shade700),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              const Text('Service', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              Text(request['service_name'] ?? request['service_type'] ?? 'Service', style: const TextStyle(fontSize: 16)),
                              const SizedBox(height: 12),
                              const Text('Worker', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              Text(request['worker_name'] ?? 'Assigning...', style: const TextStyle(fontSize: 14)),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Icon(Icons.calendar_today, size: 16, color: Colors.grey.shade600),
                                  const SizedBox(width: 8),
                                  Text('Scheduled: ${_formatDate(request['scheduled_date'])}'),
                                ],
                              ),
                              if (request['description'] != null && request['description'].toString().isNotEmpty) ...[
                                const SizedBox(height: 12),
                                const Text('Description', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                Text(request['description'], style: TextStyle(color: Colors.grey.shade700)),
                              ],
                              if (request['status'] == 'completed') ...[
                                const SizedBox(height: 16),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    OutlinedButton.icon(
                                      onPressed: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => UserRatingScreen(
                                            workerId: request['worker_id']?.toString() ?? '',
                                            requestId: request['id']?.toString() ?? '',
                                            workerName: request['worker_name'] ?? 'Worker',
                                          ),
                                        ),
                                      ),
                                      icon: const Icon(Icons.person),
                                      label: const Text('Rate Worker'),
                                    ),
                                    if (request['coworker_email'] != null)
                                      ElevatedButton.icon(
                                        onPressed: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => UserRatingScreen(
                                              workerId: request['coworker_id']?.toString() ?? request['coworker_email']?.toString() ?? '',
                                              requestId: request['id']?.toString() ?? '',
                                              workerName: 'Co-Worker',
                                            ),
                                          ),
                                        ),
                                        icon: const Icon(Icons.people),
                                        label: const Text('Rate Co-Worker'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.purple,
                                          foregroundColor: Colors.white,
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'N/A';
    try {
      DateTime d;
      if (date is String) {
        d = DateTime.parse(date);
      } else {
        d = date.toDate();
      }
      return '${d.day}/${d.month}/${d.year}';
    } catch (e) {
      return 'N/A';
    }
  }
}
