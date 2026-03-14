import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firebase_service.dart';
import '../models/worker.dart';
import '../widgets/payment_radio_group.dart';

class UserBookServiceScreen extends StatefulWidget {
  final Worker worker;
  const UserBookServiceScreen({super.key, required this.worker});

  @override
  State<UserBookServiceScreen> createState() => _UserBookServiceScreenState();
}

class _UserBookServiceScreenState extends State<UserBookServiceScreen> {
  final _descController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  String _paymentMethod = 'online';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final profile = await FirebaseService.getProfile(token);
      if (profile != null && mounted) {
        _addressController.text = profile['address'] ?? '';
        _phoneController.text = profile['phone'] ?? '';
      }
    } catch (e) {
      // ignore
    }
  }

  @override
  void dispose() {
    _descController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _bookService() async {
    if (_descController.text.isEmpty || _addressController.text.isEmpty || _phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }
    
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final profile = await FirebaseService.getProfile(token);
      
      final workerId = widget.worker.userId.isNotEmpty ? widget.worker.userId : widget.worker.id;
      debugPrint('Booking with worker_id: $workerId');
      debugPrint('Worker userId: ${widget.worker.userId}, id: ${widget.worker.id}');
      
      final requestData = {
        'worker_id': workerId,
        'worker_name': widget.worker.name,
        'service_id': widget.worker.id,
        'service_name': widget.worker.serviceType,
        'service_type': widget.worker.serviceType,
        'user_id': token,
        'user_name': profile?['name'] ?? 'User',
        'user_phone': _phoneController.text,
        'user_address': _addressController.text,
        'description': _descController.text,
        'scheduled_date': _selectedDate.toIso8601String(),
        'payment_method': _paymentMethod,
        'amount': 50.0,
        'status': 'pending',
        'created_at': DateTime.now().toIso8601String(),
      };
      
      await FirebaseService.createRequest(token, requestData);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Service booked successfully!'), backgroundColor: Colors.green));
        Navigator.pop(context);
        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint('Error booking service: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Service'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.green.shade100,
                      child: Text(
                        widget.worker.name.isNotEmpty ? widget.worker.name[0].toUpperCase() : 'W',
                        style: TextStyle(color: Colors.green.shade700, fontSize: 24),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(widget.worker.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              if (widget.worker.isVerified) ...[
                                const SizedBox(width: 8),
                                Icon(Icons.verified, color: Colors.blue.shade700, size: 18),
                              ],
                            ],
                          ),
                          Text(widget.worker.serviceType, style: TextStyle(color: Colors.grey.shade600)),
                          Row(children: [
                            const Icon(Icons.star, color: Colors.amber, size: 16),
                            const SizedBox(width: 4),
                            Text('${widget.worker.rating}'),
                            const SizedBox(width: 8),
                            Text('(${widget.worker.totalJobs} jobs)', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                          ]),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text('Service Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            TextField(
              controller: _descController,
              decoration: const InputDecoration(
                labelText: 'What do you need?',
                hintText: 'Describe the service you need...',
                prefixIcon: Icon(Icons.description),
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Your Address',
                prefixIcon: Icon(Icons.location_on),
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                prefixIcon: Icon(Icons.phone),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today, color: Colors.blue),
              title: const Text('Scheduled Date'),
              subtitle: Text('${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 60)),
                );
                if (date != null) setState(() => _selectedDate = date);
              },
            ),
            const Divider(),
            const SizedBox(height: 16),
            const Text('Payment Method', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            PaymentRadioGroup(
              groupValue: _paymentMethod,
              onChanged: (v) => setState(() => _paymentMethod = v),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Estimated Price:', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('\₹50 - \₹200', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue.shade700)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _bookService,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Confirm Booking', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
