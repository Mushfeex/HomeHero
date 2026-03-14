import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen.dart';
import 'admin_workers_screen.dart';
import 'admin_users_screen.dart';
import 'admin_coworkers_screen.dart';
import 'admin_services_screen.dart';
import 'admin_ratings_screen.dart';
import 'admin_feedback_screen.dart';
import 'admin_change_password_screen.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('HomeHero Admin Dashboard'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
             UserAccountsDrawerHeader(
              decoration: BoxDecoration(color: Colors.blue.shade700),
              accountName: const Text('Admin'),
              accountEmail: const Text('admin@homehero.com'),
            ),
            ListTile(
              leading: const Icon(Icons.people),
              title: const Text('Workers'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminWorkersScreen()),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.group),
              title: const Text('Co-Workers'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminCoWorkersScreen()),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Users'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminUsersScreen()),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.build),
              title: const Text('Services'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminServicesScreen()),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.star),
              title: const Text('Ratings & Reviews'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminRatingsScreen()),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.feedback),
              title: const Text('Feedback'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminFeedbackScreen()),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.lock),
              title: const Text('Change Password'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const AdminChangePasswordScreen()),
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
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _buildDashboardCard(
              icon: Icons.people,
              title: 'Workers',
              subtitle: 'View & Verify',
              color: Colors.blue,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminWorkersScreen()),
              ),
            ),
            _buildDashboardCard(
              icon: Icons.group,
              title: 'Co-Workers',
              subtitle: 'View All',
              color: Colors.purple,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminCoWorkersScreen()),
              ),
            ),
            _buildDashboardCard(
              icon: Icons.person,
              title: 'Users',
              subtitle: 'View All Users',
              color: Colors.green,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminUsersScreen()),
              ),
            ),
            _buildDashboardCard(
              icon: Icons.build,
              title: 'Services',
              subtitle: 'Manage Services',
              color: Colors.orange,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminServicesScreen()),
              ),
            ),
            _buildDashboardCard(
              icon: Icons.star,
              title: 'Ratings',
              subtitle: 'View Reviews',
              color: Colors.amber,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminRatingsScreen()),
              ),
            ),
            _buildDashboardCard(
              icon: Icons.feedback,
              title: 'Feedback',
              subtitle: 'User Feedback',
              color: Colors.purple,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminFeedbackScreen()),
              ),
            ),
            _buildDashboardCard(
              icon: Icons.lock,
              title: 'Security',
              subtitle: 'Change Password',
              color: Colors.red,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const AdminChangePasswordScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildDashboardCard({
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
                child: Icon(icon, size: 32, color: color),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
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
