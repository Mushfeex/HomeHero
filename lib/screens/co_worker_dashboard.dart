import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firebase_service.dart';
import 'login_screen.dart';
import 'coworker_profile_screen.dart';
import 'coworker_requests_screen.dart';
import 'coworker_history_screen.dart';
import 'coworker_ratings_screen.dart';
import 'coworker_payments_screen.dart';
import 'coworker_change_password_screen.dart';

class CoWorkerDashboard extends StatefulWidget {
  const CoWorkerDashboard({super.key});

  @override
  State<CoWorkerDashboard> createState() => _CoWorkerDashboardState();
}

class _CoWorkerDashboardState extends State<CoWorkerDashboard> {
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
    final displayName = _profile?['name'] ?? 'Co-Worker';
    final displayEmail = _profile?['email'] ?? 'coworker@homehero.com';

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
                MaterialPageRoute(builder: (_) => const CoWorkerProfileScreen()),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.assignment),
              title: const Text('Today\'s Requests'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const CoWorkerRequestsScreen()),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Request History'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const CoWorkerHistoryScreen()),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.star),
              title: const Text('Ratings'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const CoWorkerRatingsScreen()),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.payment),
              title: const Text('Payments'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const CoWorkerPaymentsScreen()),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.lock),
              title: const Text('Change Password'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const CoWorkerChangePasswordScreen()),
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
              'Co-Worker Dashboard',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _buildDashboardCard(
                    context: context,
                    icon: Icons.assignment,
                    title: 'Today\'s',
                    subtitle: 'Requests',
                    color: Colors.blue,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CoWorkerRequestsScreen()),
                    ),
                  ),
                  _buildDashboardCard(
                    context: context,
                    icon: Icons.history,
                    title: 'History',
                    subtitle: 'All Requests',
                    color: Colors.orange,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CoWorkerHistoryScreen()),
                    ),
                  ),
                  _buildDashboardCard(
                    context: context,
                    icon: Icons.payment,
                    title: 'Payments',
                    subtitle: 'View Earnings',
                    color: Colors.green,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CoWorkerPaymentsScreen()),
                    ),
                  ),
                  _buildDashboardCard(
                    context: context,
                    icon: Icons.star,
                    title: 'Ratings',
                    subtitle: 'Reviews',
                    color: Colors.amber,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CoWorkerRatingsScreen()),
                    ),
                  ),
                  _buildDashboardCard(
                    context: context,
                    icon: Icons.person,
                    title: 'Profile',
                    subtitle: 'View Info',
                    color: Colors.purple,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CoWorkerProfileScreen()),
                    ),
                  ),
                  _buildDashboardCard(
                    context: context,
                    icon: Icons.lock,
                    title: 'Security',
                    subtitle: 'Password',
                    color: Colors.red,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CoWorkerChangePasswordScreen()),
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
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
