import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firebase_service.dart';

class CoWorkerHistoryScreen extends StatefulWidget {
  const CoWorkerHistoryScreen({super.key});

  @override
  State<CoWorkerHistoryScreen> createState() => _CoWorkerHistoryScreenState();
}

class _CoWorkerHistoryScreenState extends State<CoWorkerHistoryScreen> {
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
      var requests = await FirebaseService.getCoWorkerRequestsByEmail(email);
      if (requests.isEmpty) {
        final allRequests = await FirebaseService.getWorkerRequests('');
        requests = allRequests.where((r) => r['coworker_email'] == email).toList();
      }
      setState(() {
        _requests = requests;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _saveEmailAndLoad() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('coworker_email', email);
    setState(() => _savedEmail = email);
    _loadRequestsByEmail(email);
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed': return Colors.green;
      case 'accepted': return Colors.blue;
      case 'pending': return Colors.orange;
      case 'cancelled': case 'rejected': return Colors.red;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Request History'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey.shade100,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _emailController,
                    decoration: InputDecoration(
                      hintText: 'Enter your email',
                      prefixIcon: const Icon(Icons.email),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                    ),
                    keyboardType: TextInputType.emailAddress,
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _saveEmailAndLoad,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade700),
                  child: const Text('View'),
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
                            Icon(Icons.history, size: 64, color: Colors.grey.shade400),
                            const SizedBox(height: 16),
                            Text(_savedEmail == null ? 'Enter your email' : 'No history yet',
                                style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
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
                                            color: _getStatusColor(request['status'] ?? '').withAlpha((0.1 * 255).round()),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            (request['status'] ?? 'pending').toString().toUpperCase(),
                                            style: TextStyle(
                                              color: _getStatusColor(request['status'] ?? ''),
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                        const Spacer(),
                                        Text('\$${request['amount'] ?? 0}',
                                            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade700)),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(request['service_name'] ?? 'Service',
                                        style: const TextStyle(fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 4),
                                    Text('Customer: ${request['user_name'] ?? 'N/A'}',
                                        style: TextStyle(color: Colors.grey.shade600)),
                                    Text('Phone: ${request['user_phone'] ?? 'N/A'}',
                                        style: TextStyle(color: Colors.grey.shade600)),
                                    Text('Address: ${request['user_address'] ?? 'N/A'}',
                                        style: TextStyle(color: Colors.grey.shade600)),
                                    if (request['description'] != null && request['description'].toString().isNotEmpty)
                                      Text('Note: ${request['description']}',
                                          style: TextStyle(color: Colors.grey.shade600)),
                                    const SizedBox(height: 8),
                                    Text(_formatDate(request['created_at']),
                                        style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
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

  String _formatDate(dynamic date) {
    if (date == null) return '';
    try {
      DateTime d = date is String ? DateTime.parse(date) : date.toDate();
      return '${d.day}/${d.month}/${d.year}';
    } catch (e) { return ''; }
  }
}
