import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firebase_service.dart';
import 'user_dashboard.dart';
import 'worker_dashboard.dart';
import 'co_worker_dashboard.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  bool _isLoading = false;
  String _selectedRole = 'User';

  @override
  void initState() {
    super.initState();
    _emailController.addListener(() => debugPrint('signup: email=${_emailController.text}'));
    _passwordController.addListener(() => debugPrint('signup: password_length=${_passwordController.text.length}'));
    _nameController.addListener(() => debugPrint('signup: name=${_nameController.text}'));
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final argRole = ModalRoute.of(context)?.settings.arguments as String?;
    if (argRole != null) {
      setState(() {
        _selectedRole = argRole;
      });
    }
  }

  Future<void> _createAccount(String role) async {
    setState(() => _isLoading = true);
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final name = _nameController.text.trim();

    if (email.isEmpty || password.isEmpty || name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      setState(() => _isLoading = false);
      return;
    }

    try {
      final ok = await FirebaseService.signup(email, password, role.toLowerCase(), name);
      
      if (ok) {
        if (!mounted) return;
        final prefs = await SharedPreferences.getInstance();
        
        if (role == 'User') {
          await prefs.setString("role", "user");
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const UserDashboard()),
            (route) => false,
          );
        } else if (role == 'Worker') {
          await prefs.setString("role", "worker");
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const WorkerDashboard()),
            (route) => false,
          );
        } else {
          await prefs.setString("role", "coworker");
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const CoWorkerDashboard()),
            (route) => false,
          );
        }
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Signup failed')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    // role initialization handled in didChangeDependencies

    return Scaffold(
      appBar: AppBar(
        title: Text('HomeHero'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 16),
            Icon(Icons.person_add, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() {
                      _selectedRole = 'User';
                      debugPrint('signup: role selected=$_selectedRole');
                    }),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: _selectedRole == 'User' ? Colors.blue.shade700 : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.black12),
                      ),
                      child: Center(child: Text('User', style: TextStyle(color: _selectedRole == 'User' ? Colors.white : Colors.black))),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() {
                      _selectedRole = 'Worker';
                      debugPrint('signup: role selected=$_selectedRole');
                    }),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: _selectedRole == 'Worker' ? Colors.blue.shade700 : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.black12),
                      ),
                      child: Center(child: Text('Worker', style: TextStyle(color: _selectedRole == 'Worker' ? Colors.white : Colors.black))),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() {
                      _selectedRole = 'Co-Worker';
                      debugPrint('signup: role selected=$_selectedRole');
                    }),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: _selectedRole == 'Co-Worker' ? Colors.blue.shade700 : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.black12),
                      ),
                      child: Center(child: Text('Co-Worker', style: TextStyle(color: _selectedRole == 'Co-Worker' ? Colors.white : Colors.black))),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(
                labelText: 'Password',
                prefixIcon: Icon(Icons.lock),
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : () => _createAccount(_selectedRole),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Create Account', style: TextStyle(fontSize: 16)),
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/login', arguments: _selectedRole),
              child: const Text('Already have an account? Login'),
            ),
          ],
        ),
      ),
    );
  }
}
