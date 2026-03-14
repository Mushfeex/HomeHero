import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firebase_service.dart';

class UserPaymentScreen extends StatefulWidget {
  const UserPaymentScreen({super.key});

  @override
  State<UserPaymentScreen> createState() => _UserPaymentScreenState();
}

class _UserPaymentScreenState extends State<UserPaymentScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<dynamic> _payments = [];
  List<dynamic> _requests = [];
  int _creditPoints = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final payments = await FirebaseService.getPaymentHistory(token);
      final requests = await FirebaseService.getUserRequests(token);
      final points = await FirebaseService.getCreditPoints(token);
      setState(() {
        _payments = payments;
        _requests = requests;
        _creditPoints = points;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _addPoints() async {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Balance'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Amount', prefixText: '₹'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                final prefs = await SharedPreferences.getInstance();
                final token = prefs.getString('token') ?? '';
                final amount = int.tryParse(controller.text) ?? 0;
                await FirebaseService.addCreditPoints(token, amount);
                Navigator.pop(context);
                _loadData();
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment & Bookings'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Balance'),
            Tab(text: 'Bookings'),
            Tab(text: 'History'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildBalanceTab(),
                _buildBookingsTab(),
                _buildHistoryTab(),
              ],
            ),
    );
  }

  Widget _buildBalanceTab() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: Colors.teal.shade100, shape: BoxShape.circle),
            child: Icon(Icons.account_balance_wallet, size: 64, color: Colors.teal.shade700),
          ),
          const SizedBox(height: 24),
          const Text('Available Balance', style: TextStyle(fontSize: 16)),
          const SizedBox(height: 8),
            Text(
              '₹$_creditPoints',
              style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.blue.shade700),
            ),
          const SizedBox(height: 8),
          Text('Balance', style: TextStyle(color: Colors.grey.shade600)),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _addPoints,
            icon: const Icon(Icons.add),
            label: const Text('Add Balance'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade700,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingsTab() {
    if (_requests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment_outlined, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text('No bookings yet', style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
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
                        '₹${request['amount'] ?? 0}',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.blue.shade700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('Service Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const Divider(),
                  _buildDetailRow(Icons.build, 'Service', request['service_name'] ?? 'N/A'),
                  _buildDetailRow(Icons.person, 'Worker', request['worker_name'] ?? 'Pending'),
                  const SizedBox(height: 12),
                  const Text('Contact Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const Divider(),
                  _buildDetailRow(Icons.person_outline, 'Name', request['user_name'] ?? 'N/A'),
                  _buildDetailRow(Icons.phone, 'Phone', request['user_phone'] ?? 'N/A'),
                  _buildDetailRow(Icons.location_on, 'Address', request['user_address'] ?? 'N/A'),
                  const SizedBox(height: 12),
                  const Text('Schedule', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const Divider(),
                  _buildDetailRow(Icons.calendar_today, 'Date', _formatDate(request['scheduled_date'])),
                  _buildDetailRow(Icons.access_time, 'Booked', _formatDate(request['created_at'])),
                  if (request['description'] != null && request['description'].toString().isNotEmpty) ...[
                    const SizedBox(height: 12),
                    const Text('Notes', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const Divider(),
                    Text(request['description'], style: TextStyle(color: Colors.grey.shade700)),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey.shade600),
          const SizedBox(width: 8),
          Text('$label: ', style: TextStyle(color: Colors.grey.shade600)),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }

  Widget _buildHistoryTab() {
    if (_payments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text('No payment history', style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _payments.length,
        itemBuilder: (context, index) {
          final payment = _payments[index];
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
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.green.shade100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.payment, color: Colors.green.shade700),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '₹${payment['amount'] ?? 0}',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                            ),
                            Text(
                              (payment['status'] ?? 'completed').toString().toUpperCase(),
                              style: TextStyle(color: Colors.green.shade700, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(_formatDate(payment['created_at']), style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                          Text(payment['method'] ?? 'Online', style: TextStyle(color: Colors.grey.shade500, fontSize: 10)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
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
