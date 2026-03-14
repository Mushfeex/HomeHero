import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firebase_service.dart';

class UserChangePasswordScreen extends StatefulWidget {
  const UserChangePasswordScreen({super.key});

  @override
  State<UserChangePasswordScreen> createState() => _UserChangePasswordScreenState();
}

class _UserChangePasswordScreenState extends State<UserChangePasswordScreen> {
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _changePassword() async {
    if (_oldPasswordController.text.isEmpty || _newPasswordController.text.isEmpty || _confirmPasswordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }
    if (_newPasswordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('New passwords do not match')));
      return;
    }
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final success = await FirebaseService.changePassword(token, _newPasswordController.text);
      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password changed successfully'), backgroundColor: Colors.green));
          _oldPasswordController.clear(); _newPasswordController.clear(); _confirmPasswordController.clear();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to change password'), backgroundColor: Colors.red));
        }
      }
    } catch (e) {}
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Change Password'), backgroundColor: Colors.blue.shade700, foregroundColor: Colors.white),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Icon(Icons.lock_outline, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 24),
          Text('Change Your Password', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.grey.shade800), textAlign: TextAlign.center),
          const SizedBox(height: 32),
          TextField(controller: _oldPasswordController, decoration: const InputDecoration(labelText: 'Current Password', prefixIcon: Icon(Icons.lock), border: OutlineInputBorder()), obscureText: true),
          const SizedBox(height: 16),
          TextField(controller: _newPasswordController, decoration: const InputDecoration(labelText: 'New Password', prefixIcon: Icon(Icons.lock_open), border: OutlineInputBorder()), obscureText: true),
          const SizedBox(height: 16),
          TextField(controller: _confirmPasswordController, decoration: const InputDecoration(labelText: 'Confirm New Password', prefixIcon: Icon(Icons.lock_outline), border: OutlineInputBorder()), obscureText: true),
          const SizedBox(height: 24),
          ElevatedButton(onPressed: _isLoading ? null : _changePassword, style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade700, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16)), child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('Change Password', style: TextStyle(fontSize: 16))),
        ]),
      ),
    );
  }
}
