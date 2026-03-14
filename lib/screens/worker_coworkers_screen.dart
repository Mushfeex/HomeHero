import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firebase_service.dart';
import '../models/coworker.dart';

class WorkerCoWorkersScreen extends StatefulWidget {
  const WorkerCoWorkersScreen({super.key});

  @override
  State<WorkerCoWorkersScreen> createState() => _WorkerCoWorkersScreenState();
}

class _WorkerCoWorkersScreenState extends State<WorkerCoWorkersScreen> {
  List<dynamic> _coworkers = [];
  List<dynamic> _pendingRequests = [];
  bool _isLoading = true;
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCoWorkers();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _loadCoWorkers() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final coworkers = await FirebaseService.getCoWorkers(token);
      setState(() {
        _coworkers = coworkers;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadPendingRequests() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final requests = await FirebaseService.getWorkerRequests(token);
      final pending = requests.where((r) => r['status'] == 'accepted' || r['status'] == 'pending').toList();
      setState(() {
        _pendingRequests = pending;
      });
    } catch (e) {
      debugPrint('Error loading requests: $e');
    }
  }

  Future<void> _assignWork(String coworkerId, String coworkerEmail, String requestId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      await FirebaseService.assignCoWorker(token, requestId, coworkerId, coworkerEmail);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Work assigned successfully'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  void _showCoWorkerDetails(CoWorker coworker) {
    _loadPendingRequests();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => StatefulBuilder(
          builder: (context, setModalState) => SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 35,
                      backgroundColor: Colors.purple.shade100,
                      child: Text(
                        coworker.name.isNotEmpty ? coworker.name[0].toUpperCase() : 'C',
                        style: TextStyle(fontSize: 28, color: Colors.purple.shade700),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            coworker.name,
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: coworker.isActive ? Colors.green.shade100 : Colors.red.shade100,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  coworker.isActive ? 'Active' : 'Inactive',
                                  style: TextStyle(
                                    color: coworker.isActive ? Colors.green : Colors.red,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Row(
                                children: [
                                  const Icon(Icons.star, color: Colors.amber, size: 16),
                                  Text(' ${coworker.rating.toStringAsFixed(1)}'),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 32),
                const Text('Contact Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 12),
                _buildDetailRow(Icons.email, 'Email', coworker.email),
                _buildDetailRow(Icons.phone, 'Phone', coworker.phone),
                const SizedBox(height: 20),
                const Text('Assign Work', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 12),
                if (_pendingRequests.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.grey.shade600),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'No pending requests to assign',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...(_pendingRequests.map((request) {
                    final isAssigned = request['coworker_email'] == coworker.email;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Icon(
                          isAssigned ? Icons.check_circle : Icons.assignment,
                          color: isAssigned ? Colors.green : Colors.blue,
                        ),
                        title: Text(request['service_name'] ?? 'Service'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('User: ${request['user_name'] ?? 'N/A'}'),
                            if (isAssigned)
                              Text(
                                'Status: ${request['status'] ?? ''}',
                                style: TextStyle(
                                  color: request['status'] == 'completed' ? Colors.green : Colors.blue,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                          ],
                        ),
                        trailing: isAssigned
                            ? Text(
                                request['status']?.toString().toUpperCase() ?? '',
                                style: TextStyle(
                                  color: request['status'] == 'completed' ? Colors.green : Colors.blue,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              )
                            : ElevatedButton(
                                onPressed: () => _assignWork(coworker.id, coworker.email, request['id']),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Assign'),
                              ),
                      ),
                    );
                  }).toList()),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _removeCoWorker(coworker.id);
                    },
                    icon: const Icon(Icons.delete, color: Colors.red),
                    label: const Text('Remove Co-worker', style: TextStyle(color: Colors.red)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.red),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey.shade600),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
              Text(value, style: const TextStyle(fontSize: 14)),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _addCoWorker() async {
    if (_nameController.text.isEmpty || _emailController.text.isEmpty || _phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      await FirebaseService.addCoWorker(token, {
        'name': _nameController.text,
        'email': _emailController.text,
        'phone': _phoneController.text,
      });
      if (mounted) {
        Navigator.pop(context);
        _nameController.clear();
        _emailController.clear();
        _phoneController.clear();
        _loadCoWorkers();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _removeCoWorker(String coworkerId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      await FirebaseService.removeCoWorker(token, coworkerId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Co-worker removed')));
        _loadCoWorkers();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Co-worker'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Name')),
              const SizedBox(height: 12),
              TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email'), keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 12),
              TextField(controller: _phoneController, decoration: const InputDecoration(labelText: 'Phone'), keyboardType: TextInputType.phone),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: _addCoWorker, child: const Text('Add')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Co-workers'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        backgroundColor: Colors.blue.shade700,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _coworkers.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.people_outline, size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      Text('No co-workers added yet', style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadCoWorkers,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _coworkers.length,
                    itemBuilder: (context, index) {
                      final coworker = CoWorker.fromJson(_coworkers[index]);
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: InkWell(
                          onTap: () => _showCoWorkerDetails(coworker),
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: Colors.purple.shade100,
                                      child: Text(
                                        coworker.name.isNotEmpty ? coworker.name[0].toUpperCase() : 'C',
                                        style: TextStyle(color: Colors.purple.shade700),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(coworker.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                          Row(
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: coworker.isActive ? Colors.green.shade100 : Colors.red.shade100,
                                                  borderRadius: BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  coworker.isActive ? 'Active' : 'Inactive',
                                                  style: TextStyle(color: coworker.isActive ? Colors.green : Colors.red, fontSize: 10),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              const Icon(Icons.star, color: Colors.amber, size: 14),
                                              Text(' ${coworker.rating.toStringAsFixed(1)}', style: const TextStyle(fontSize: 12)),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(Icons.chevron_right, color: Colors.grey),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Icon(Icons.email, size: 14, color: Colors.grey.shade600),
                                    const SizedBox(width: 6),
                                    Expanded(child: Text(coworker.email, style: TextStyle(fontSize: 13, color: Colors.grey.shade700))),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(Icons.phone, size: 14, color: Colors.grey.shade600),
                                    const SizedBox(width: 6),
                                    Text(coworker.phone, style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text('Tap to view details & assign work', style: TextStyle(fontSize: 11, color: Colors.blue.shade400, fontStyle: FontStyle.italic)),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
