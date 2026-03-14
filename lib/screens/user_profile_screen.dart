import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firebase_service.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  Map<String, dynamic>? _profile;
  bool _isLoading = true;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final profile = await FirebaseService.getProfile(token);
      if (profile != null) {
        setState(() {
          _profile = profile;
          _nameController.text = profile['name'] ?? '';
          _phoneController.text = profile['phone'] ?? '';
          _addressController.text = profile['address'] ?? '';
        });
      }
    } catch (e) {}
    setState(() => _isLoading = false);
  }

  Future<void> _updateProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final success = await FirebaseService.updateProfile(token, {
        'name': _nameController.text,
        'phone': _phoneController.text,
        'address': _addressController.text,
      });
      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile updated successfully'), backgroundColor: Colors.green),
          );
          setState(() => _isEditing = false);
          _loadProfile();
        }
      }
    } catch (e) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        actions: [
          if (!_isEditing)
            IconButton(icon: const Icon(Icons.edit), onPressed: () => setState(() => _isEditing = true))
          else
            IconButton(icon: const Icon(Icons.close), onPressed: () { setState(() => _isEditing = false); _loadProfile(); }),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  CircleAvatar(radius: 60, backgroundColor: Colors.blue.shade100, child: Icon(Icons.person, size: 60, color: Colors.blue.shade700)),
                  const SizedBox(height: 24),
                  if (_isEditing)
                    Column(
                      children: [
                        TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Name', prefixIcon: Icon(Icons.person), border: OutlineInputBorder())),
                        const SizedBox(height: 16),
                        TextField(controller: _phoneController, decoration: const InputDecoration(labelText: 'Phone', prefixIcon: Icon(Icons.phone), border: OutlineInputBorder()), keyboardType: TextInputType.phone),
                        const SizedBox(height: 16),
                        TextField(controller: _addressController, decoration: const InputDecoration(labelText: 'Address', prefixIcon: Icon(Icons.location_on), border: OutlineInputBorder()), maxLines: 2),
                        const SizedBox(height: 24),
                        SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _updateProfile, style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade700, padding: const EdgeInsets.symmetric(vertical: 16)), child: const Text('Save Changes', style: TextStyle(color: Colors.white)))),
                      ],
                    )
                  else
                    Column(
                      children: [
                        _buildInfoRow(Icons.person, 'Name', _profile?['name'] ?? 'Not set'),
                        const Divider(),
                        _buildInfoRow(Icons.email, 'Email', _profile?['email'] ?? 'Not set'),
                        const Divider(),
                        _buildInfoRow(Icons.phone, 'Phone', _profile?['phone'] ?? 'Not set'),
                        const Divider(),
                        _buildInfoRow(Icons.location_on, 'Address', _profile?['address'] ?? 'Not set'),
                        const Divider(),
                        _buildInfoRow(Icons.credit_card, 'Credit Points', '${_profile?['credit_points'] ?? 0}'),
                      ],
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [Icon(icon, color: Colors.blue.shade700), const SizedBox(width: 16), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)), Text(value, style: const TextStyle(fontSize: 16))]))]),
    );
  }
}
