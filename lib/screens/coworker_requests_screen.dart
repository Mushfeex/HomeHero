import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firebase_service.dart';

class CoWorkerRequestsScreen extends StatefulWidget {
  const CoWorkerRequestsScreen({super.key});

  @override
  State<CoWorkerRequestsScreen> createState() => _CoWorkerRequestsScreenState();
}

class _CoWorkerRequestsScreenState extends State<CoWorkerRequestsScreen> {
  List<dynamic> _requests = [];
  bool _isLoading = true;
  final _emailController = TextEditingController();
  String? _savedEmail;

  @override
  void initState() {
    super.initState();
    _loadSavedEmail();
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('coworker_email');
    if (email != null) {
      setState(() {
        _savedEmail = email;
        _emailController.text = email;
      });
      _loadRequestsByEmail(email);
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadRequestsByEmail(String email) async {
    setState(() => _isLoading = true);
    try {
      debugPrint('Loading requests for email: $email');
      final requests = await FirebaseService.getCoWorkerRequestsByEmail(email);
      debugPrint('Requests found: ${requests.length}');
      setState(() {
        _requests = requests;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading coworker requests: $e');
      setState(() => _isLoading = false);
    }
  }

  void _saveEmailAndLoad() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your email')),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('coworker_email', email);
    
    setState(() => _savedEmail = email);
    _loadRequestsByEmail(email);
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

  Future<void> _updateStatus(String requestId, String status) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      await FirebaseService.updateRequestStatus(token, requestId, status);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Request $status'), backgroundColor: Colors.green),
        );
        if (_savedEmail != null) {
          _loadRequestsByEmail(_savedEmail!);
        }
      }
    } catch (e) {
      debugPrint('Error updating status: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Assignments'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey.shade100,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Enter your email to view assigned work',
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _emailController,
                        decoration: InputDecoration(
                          hintText: 'Your email',
                          prefixIcon: const Icon(Icons.email),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        keyboardType: TextInputType.emailAddress,
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _saveEmailAndLoad,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade700,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      ),
                      child: const Text('View'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _requests.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.assignment_outlined, size: 64, color: Colors.grey.shade400),
                            const SizedBox(height: 16),
                            Text(
                              _savedEmail == null ? 'Enter your email above' : 'No assigned work yet',
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                            ),
                            if (_savedEmail != null) ...[
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: () => _loadRequestsByEmail(_savedEmail!),
                                icon: const Icon(Icons.refresh),
                                label: const Text('Refresh'),
                              ),
                            ],
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => _loadRequestsByEmail(_savedEmail!),
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _requests.length,
                          itemBuilder: (context, index) {
                            final request = _requests[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: _getStatusColor(request['status'] ?? 'pending').withAlpha((0.1 * 255).round()),
                                            borderRadius: BorderRadius.circular(8),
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
                                          '\$${request['amount'] ?? 0}',
                                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blue.shade700),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      request['service_name'] ?? 'Service',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Icon(Icons.person, size: 16, color: Colors.grey.shade600),
                                        const SizedBox(width: 8),
                                        Text('Customer: ${request['user_name'] ?? 'N/A'}'),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Icon(Icons.phone, size: 16, color: Colors.grey.shade600),
                                        const SizedBox(width: 8),
                                        Text(request['user_phone'] ?? 'N/A'),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Icon(Icons.location_on, size: 16, color: Colors.grey.shade600),
                                        const SizedBox(width: 8),
                                        Expanded(child: Text(request['user_address'] ?? 'N/A')),
                                      ],
                                    ),
                                    if (request['description'] != null && request['description'].toString().isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Icon(Icons.description, size: 16, color: Colors.grey.shade600),
                                          const SizedBox(width: 8),
                                          Expanded(child: Text(request['description'])),
                                        ],
                                      ),
                                    ],
                                    const SizedBox(height: 16),
                                    if (request['status'] == 'pending') ...[
                                      Row(
                                        children: [
                                          Expanded(
                                            child: ElevatedButton.icon(
                                              onPressed: () => _updateStatus(request['id'], 'accepted'),
                                              icon: const Icon(Icons.check),
                                              label: const Text('Accept'),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.green,
                                                foregroundColor: Colors.white,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: OutlinedButton.icon(
                                              onPressed: () => _updateStatus(request['id'], 'rejected'),
                                              icon: const Icon(Icons.close),
                                              label: const Text('Reject'),
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor: Colors.red,
                                                side: const BorderSide(color: Colors.red),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                    if (request['status'] == 'accepted') ...[
                                      SizedBox(
                                        width: double.infinity,
                                        child: ElevatedButton.icon(
                                          onPressed: () => _updateStatus(request['id'], 'completed'),
                                          icon: const Icon(Icons.check_circle),
                                          label: const Text('Mark as Completed'),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.green,
                                            foregroundColor: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
