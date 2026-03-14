import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firebase_service.dart';
import 'login_screen.dart';
import 'user_profile_screen.dart';
import 'user_services_screen.dart';
import 'user_workers_screen.dart';
import 'user_requests_screen.dart';
import 'user_payment_screen.dart';
import 'user_history_screen.dart';
import 'user_feedback_screen.dart';
import 'user_change_password_screen.dart';

class UserDashboard extends StatefulWidget {
  const UserDashboard({super.key});

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {
  Map<String, dynamic>? _profile;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final profile = await FirebaseService.getProfile(token);
      if (mounted) setState(() => _profile = profile);
    } catch (e) {
      // ignore
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayName = _profile?['name'] ?? 'User';
    final displayEmail = _profile?['email'] ?? 'user@homehero.com';

    return Scaffold(
      appBar: AppBar(
        title: const Text('HomeHero'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              decoration: BoxDecoration(color: Colors.blue.shade700),
              accountName: Text(displayName),
              accountEmail: Text(displayEmail),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Profile'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const UserProfileScreen()),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.build),
              title: const Text('Services'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const UserServicesScreen()),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.search),
              title: const Text('Find Workers'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const UserWorkersScreen()),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.assignment),
              title: const Text('My Requests'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const UserRequestsScreen()),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('History'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const UserHistoryScreen()),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.payment),
              title: const Text('Payment'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const UserPaymentScreen()),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.feedback),
              title: const Text('Feedback'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const UserFeedbackScreen()),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.lock),
              title: const Text('Change Password'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const UserChangePasswordScreen()),
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.clear();
                if (context.mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                }
              },
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'User Dashboard',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _buildDashboardCard(
                    context: context,
                    icon: Icons.build,
                    title: 'Services',
                    subtitle: 'Browse Services',
                    color: Colors.blue,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const UserServicesScreen()),
                    ),
                  ),
                  _buildDashboardCard(
                    context: context,
                    icon: Icons.search,
                    title: 'Workers',
                    subtitle: 'Find Workers',
                    color: Colors.green,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const UserWorkersScreen()),
                    ),
                  ),
                  _buildDashboardCard(
                    context: context,
                    icon: Icons.assignment,
                    title: 'Requests',
                    subtitle: 'My Requests',
                    color: Colors.orange,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const UserRequestsScreen()),
                    ),
                  ),
                  _buildDashboardCard(
                    context: context,
                    icon: Icons.history,
                    title: 'History',
                    subtitle: 'Past Jobs',
                    color: Colors.purple,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const UserHistoryScreen()),
                    ),
                  ),
                  _buildDashboardCard(
                    context: context,
                    icon: Icons.payment,
                    title: 'Payment',
                    subtitle: 'Make Payment',
                    color: Colors.teal,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const UserPaymentScreen()),
                    ),
                  ),
                  _buildDashboardCard(
                    context: context,
                    icon: Icons.feedback,
                    title: 'Feedback',
                    subtitle: 'Send Feedback',
                    color: Colors.pink,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const UserFeedbackScreen()),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildDashboardCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withAlpha((0.1 * 255).round()),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 28, color: color),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
