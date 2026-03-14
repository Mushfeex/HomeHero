import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firebase_service.dart';

class UserCreditPointsScreen extends StatefulWidget {
  const UserCreditPointsScreen({super.key});

  @override
  State<UserCreditPointsScreen> createState() => _UserCreditPointsScreenState();
}

class _UserCreditPointsScreenState extends State<UserCreditPointsScreen> {
  int _creditPoints = 0;
  bool _isLoading = true;

  @override
  void initState() { super.initState(); _loadCredits(); }

  Future<void> _loadCredits() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final points = await FirebaseService.getCreditPoints(token);
      setState(() { _creditPoints = points; _isLoading = false; });
    } catch (e) { setState(() => _isLoading = false); }
  }

  Future<void> _addPoints() async {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Credit Points'),
        content: TextField(controller: controller, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Points')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: () async {
            if (controller.text.isNotEmpty) {
              final prefs = await SharedPreferences.getInstance();
              final token = prefs.getString('token') ?? '';
              await FirebaseService.addCreditPoints(token, int.parse(controller.text));
              Navigator.pop(context);
              _loadCredits();
            }
          }, child: const Text('Add')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Credit Points'), backgroundColor: Colors.blue.shade700, foregroundColor: Colors.white),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: Colors.teal.shade100, shape: BoxShape.circle), child: Icon(Icons.credit_card, size: 64, color: Colors.teal.shade700)),
                const SizedBox(height: 24),
                const Text('Available Credit Points', style: TextStyle(fontSize: 16)),
                Text('$_creditPoints', style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.blue.shade700)),
                const SizedBox(height: 24),
                ElevatedButton.icon(onPressed: _addPoints, icon: const Icon(Icons.add), label: const Text('Add Points'), style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade700, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16))),
              ]),
            ),
    );
  }
}
