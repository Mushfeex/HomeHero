import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firebase_service.dart';

class CoWorkerPaymentsScreen extends StatefulWidget {
  const CoWorkerPaymentsScreen({super.key});

  @override
  State<CoWorkerPaymentsScreen> createState() => _CoWorkerPaymentsScreenState();
}

class _CoWorkerPaymentsScreenState extends State<CoWorkerPaymentsScreen> {
  List<dynamic> _payments = [];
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
      _loadPaymentsByEmail(email);
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadPaymentsByEmail(String email) async {
    setState(() => _isLoading = true);
    try {
      final payments = await FirebaseService.getCoWorkerPaymentsByEmail(email);
      setState(() {
        _payments = payments;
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
    _loadPaymentsByEmail(email);
  }

  double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }

  double _totalEarnings() {
    return _payments.fold<double>(0, (sum, item) => sum + _toDouble(item['amount']));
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Payments'),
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
          if (_savedEmail != null) ...[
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
          ],
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _savedEmail == null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.email, size: 64, color: Colors.grey.shade400),
                            const SizedBox(height: 16),
                            Text('Enter your email to view payments',
                                style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
                          ],
                        ),
                      )
                    : _payments.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.payment_outlined, size: 64, color: Colors.grey.shade400),
                                const SizedBox(height: 16),
                                Text('No payments yet',
                                    style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: () => _loadPaymentsByEmail(_savedEmail!),
                            child: ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _payments.length,
                              itemBuilder: (context, index) {
                                final payment = _payments[index];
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
                                              padding: const EdgeInsets.all(12),
                                              decoration: BoxDecoration(
                                                color: Colors.green.shade100,
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              child: Icon(Icons.arrow_downward, color: Colors.green.shade700),
                                            ),
                                            const SizedBox(width: 16),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    '₹${_toDouble(payment['amount']).toStringAsFixed(2)}',
                                                    style: const TextStyle(
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 18,
                                                    ),
                                                  ),
                                                  Text(
                                                    payment['service_name'] ?? 'Payment',
                                                    style: TextStyle(
                                                      color: Colors.grey.shade600,
                                                      fontSize: 13,
                                                    ),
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
                                                    style: TextStyle(
                                                      color: Colors.green.shade700,
                                                      fontSize: 10,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  _formatDate(payment['created_at']),
                                                  style: TextStyle(
                                                    color: Colors.grey.shade500,
                                                    fontSize: 11,
                                                  ),
                                                ),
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
                          ),
          ),
        ],
      ),
    );
  }
}
