import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firebase_service.dart';

class WorkerPaymentsScreen extends StatefulWidget {
  const WorkerPaymentsScreen({super.key});

  @override
  State<WorkerPaymentsScreen> createState() => _WorkerPaymentsScreenState();
}

class _WorkerPaymentsScreenState extends State<WorkerPaymentsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<dynamic> _payments = [];
  List<dynamic> _coworkers = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadPayments();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadPayments() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      if (token.isEmpty) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'No active session found. Please login again.';
        });
        return;
      }

      final data = await FirebaseService.getPaymentDetails(token);
      final coworkers = await FirebaseService.getCoWorkers(token);
      setState(() {
        _payments = data;
        _coworkers = coworkers;
        _isLoading = false;
      });
    } catch (_) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Unable to load payments. Pull down to retry.';
      });
    }
  }

  double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }

  double _totalEarnings() {
    return _payments.fold<double>(
      0,
      (sum, item) => sum + _toDouble(item['amount']),
    );
  }

  double _totalPaidToCoworkers() {
    return _payments
        .where((p) => p['type'] == 'payout')
        .fold<double>(0, (sum, item) => sum + _toDouble(item['amount']));
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'N/A';
    try {
      final parsed = date is DateTime ? date : date.toDate() as DateTime;
      return '${parsed.day}/${parsed.month}/${parsed.year}';
    } catch (_) {
      return 'N/A';
    }
  }

  void _showPayCoworkerDialog() {
    final amountController = TextEditingController();
    String? selectedCoworkerEmail;
    String? selectedCoworkerName;

    if (_coworkers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No coworkers found. Add coworkers first.')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Pay Coworker'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Select Coworker'),
                items: _coworkers.map<DropdownMenuItem<String>>((cw) {
                  return DropdownMenuItem<String>(
                    value: cw['email'] as String?,
                    child: Text(cw['name'] ?? cw['email'] ?? 'Unknown'),
                  );
                }).toList(),
                onChanged: (value) {
                  setDialogState(() {
                    selectedCoworkerEmail = value;
                    final cw = _coworkers.firstWhere((c) => c['email'] == value, orElse: () => {});
                    selectedCoworkerName = cw['name'];
                  });
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  prefixText: '₹ ',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (selectedCoworkerEmail == null || amountController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please select coworker and enter amount')),
                  );
                  return;
                }

                final amount = double.tryParse(amountController.text) ?? 0;
                if (amount <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter valid amount')),
                  );
                  return;
                }

                final prefs = await SharedPreferences.getInstance();
                final token = prefs.getString('token') ?? '';

                final success = await FirebaseService.payCoworkerWithDetails(
                  token,
                  selectedCoworkerEmail!,
                  amount,
                  selectedCoworkerName ?? 'Service',
                );

                if (success) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Payment sent successfully!'), backgroundColor: Colors.green),
                  );
                  _loadPayments();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Failed to send payment'), backgroundColor: Colors.red),
                  );
                }
              },
              child: const Text('Pay'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payments'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Earnings'),
            Tab(text: 'Payouts'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showPayCoworkerDialog,
        icon: const Icon(Icons.send),
        label: const Text('Pay Coworker'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadPayments,
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildEarningsTab(),
                  _buildPayoutsTab(),
                ],
              ),
            ),
    );
  }

  Widget _buildEarningsTab() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          color: Colors.green.shade50,
          child: Column(
            children: [
              Text(
                'Total Earnings',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
              ),
              const SizedBox(height: 8),
              Text(
                '₹${_totalEarnings().toStringAsFixed(2)}',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.green.shade700),
              ),
            ],
          ),
        ),
        if (_errorMessage != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(_errorMessage!, style: TextStyle(color: Colors.red.shade700)),
          ),
        Expanded(
          child: _payments.where((p) => p['type'] != 'payout').isEmpty
              ? const Center(child: Text('No earnings yet'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _payments.where((p) => p['type'] != 'payout').length,
                  itemBuilder: (context, index) {
                    final payment = _payments.where((p) => p['type'] != 'payout').toList()[index];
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
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade100,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(Icons.arrow_downward, color: Colors.green.shade700),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '₹${_toDouble(payment['amount']).toStringAsFixed(2)}',
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                                      ),
                                      Text(
                                        payment['service_name'] ?? payment['description'] ?? 'Service Payment',
                                        style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.green.shade100,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        (payment['status'] ?? 'completed').toString().toUpperCase(),
                                        style: TextStyle(color: Colors.green.shade700, fontSize: 10, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _formatDate(payment['created_at']),
                                      style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            if (payment['user_name'] != null) ...[
                              const Divider(height: 20),
                              Row(
                                children: [
                                  Icon(Icons.person, size: 16, color: Colors.grey.shade600),
                                  const SizedBox(width: 8),
                                  Text('Customer: ${payment['user_name']}', style: TextStyle(color: Colors.grey.shade600)),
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
      ],
    );
  }

  Widget _buildPayoutsTab() {
    final payouts = _payments.where((p) => p['type'] == 'payout').toList();
    
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          color: Colors.orange.shade50,
          child: Column(
            children: [
              Text(
                'Total Paid to Coworkers',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
              ),
              const SizedBox(height: 8),
              Text(
                '₹${_totalPaidToCoworkers().toStringAsFixed(2)}',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.orange.shade700),
              ),
            ],
          ),
        ),
        Expanded(
          child: payouts.isEmpty
              ? const Center(child: Text('No payouts to coworkers yet'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: payouts.length,
                  itemBuilder: (context, index) {
                    final payment = payouts[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.orange.shade100,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.arrow_upward, color: Colors.orange.shade700),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '₹${_toDouble(payment['amount']).toStringAsFixed(2)}',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                                  ),
                                  Text(
                                    'To: ${payment['coworker_email'] ?? 'Coworker'}',
                                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                                  ),
                                  Text(
                                    payment['service_name'] ?? '',
                                    style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade100,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    (payment['status'] ?? 'paid').toString().toUpperCase(),
                                    style: TextStyle(color: Colors.green.shade700, fontSize: 10, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _formatDate(payment['created_at']),
                                  style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
