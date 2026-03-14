import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firebase_service.dart';
import 'login_screen.dart';
import 'worker_profile_screen.dart';
import 'worker_coworkers_screen.dart';
import 'worker_services_screen.dart';
import 'worker_requests_screen.dart';
import 'worker_today_requests_screen.dart';
import 'worker_payments_screen.dart';
import 'worker_ratings_screen.dart';
import 'worker_change_password_screen.dart';
import 'worker_register_screen.dart';

class WorkerDashboard extends StatefulWidget {
  const WorkerDashboard({super.key});

  @override
  State<WorkerDashboard> createState() => _WorkerDashboardState();
}

class _WorkerDashboardState extends State<WorkerDashboard> {
  Map<String, dynamic>? _profile;
  Map<String, dynamic>? _workerProfile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final profile = await FirebaseService.getProfile(token);
      
      final workerDocs = await FirebaseFirestore.instance
          .collection('workers')
          .doc(token)
          .get();
      
      if (mounted) {
        setState(() {
          _profile = profile;
          _workerProfile = workerDocs.data();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('HomeHero'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      drawer: _buildDrawer(context),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _workerProfile == null
              ? _buildRegistrationPrompt()
              : _buildDashboardGrid(),
    );
  }

  Widget _buildRegistrationPrompt() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.work_outline, size: 80, color: Colors.grey.shade400),
            const SizedBox(height: 24),
            const Text(
              'Complete Your Registration',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Register your worker profile to start receiving jobs',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const WorkerRegisterScreen()),
                );
                _loadData();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade700,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Register Now', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardGrid() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Worker Dashboard',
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
                  title: 'Requests',
                  subtitle: 'View & Verify',
                  color: Colors.blue,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const WorkerRequestsScreen()),
                  ),
                ),
                _buildDashboardCard(
                  context: context,
                  icon: Icons.today,
                  title: 'Today',
                  subtitle: "Today's Requests",
                  color: Colors.orange,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const WorkerTodayRequestsScreen()),
                  ),
                ),
                _buildDashboardCard(
                  context: context,
                  icon: Icons.build,
                  title: 'Services',
                  subtitle: 'Manage Services',
                  color: Colors.green,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const WorkerServicesScreen()),
                  ),
                ),
                _buildDashboardCard(
                  context: context,
                  icon: Icons.people,
                  title: 'Co-workers',
                  subtitle: 'Manage Team',
                  color: Colors.purple,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const WorkerCoWorkersScreen()),
                  ),
                ),
                _buildDashboardCard(
                  context: context,
                  icon: Icons.payment,
                  title: 'Payments',
                  subtitle: 'Payment History',
                  color: Colors.teal,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const WorkerPaymentsScreen()),
                  ),
                ),
                _buildDashboardCard(
                  context: context,
                  icon: Icons.star,
                  title: 'Ratings',
                  subtitle: 'View Reviews',
                  color: Colors.amber,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const WorkerRatingsScreen()),
                  ),
                ),
                _buildDashboardCard(
                  context: context,
                  icon: Icons.person,
                  title: 'Profile',
                  subtitle: 'View & Update',
                  color: Colors.indigo,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const WorkerProfileScreen()),
                  ),
                ),
                _buildDashboardCard(
                  context: context,
                  icon: Icons.lock,
                  title: 'Security',
                  subtitle: 'Change Password',
                  color: Colors.red,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const WorkerChangePasswordScreen()),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardCard({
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
              const SizedBox(height: 4),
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

  Widget _buildDrawer(BuildContext context) {
    final displayName = _profile?['name'] ?? 'Worker';
    final displayEmail = _profile?['email'] ?? 'worker@homehero.com';

    return Drawer(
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
              MaterialPageRoute(builder: (_) => const WorkerProfileScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.assignment),
            title: const Text('Requests'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WorkerRequestsScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.today),
            title: const Text('Today\'s Requests'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const WorkerTodayRequestsScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.build),
            title: const Text('Services'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WorkerServicesScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.people),
            title: const Text('Co-workers'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WorkerCoWorkersScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.payment),
            title: const Text('Payments'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WorkerPaymentsScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.star),
            title: const Text('Ratings'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WorkerRatingsScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.lock),
            title: const Text('Change Password'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const WorkerChangePasswordScreen()),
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
    );
  }
}
