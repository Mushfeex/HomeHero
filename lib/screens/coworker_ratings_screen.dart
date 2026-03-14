import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firebase_service.dart';

class CoWorkerRatingsScreen extends StatefulWidget {
  const CoWorkerRatingsScreen({super.key});

  @override
  State<CoWorkerRatingsScreen> createState() => _CoWorkerRatingsScreenState();
}

class _CoWorkerRatingsScreenState extends State<CoWorkerRatingsScreen> {
  List<dynamic> _ratings = [];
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
      _loadRatingsByEmail(email);
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadRatingsByEmail(String email) async {
    setState(() => _isLoading = true);
    try {
      debugPrint('Loading ratings for email: $email');
      var ratings = await FirebaseService.getCoworkerRatingsByEmail(email);
      debugPrint('Ratings found by coworker_id: ${ratings.length}');
      
      if (ratings.isEmpty) {
        ratings = await FirebaseService.getAllRatingsForCoworker(email);
        debugPrint('Ratings found by fallback: ${ratings.length}');
      }
      
      setState(() {
        _ratings = ratings;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading coworker ratings: $e');
      setState(() => _isLoading = false);
    }
  }

  void _saveEmailAndLoad() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your email')),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('coworker_email', email);
    
    setState(() => _savedEmail = email);
    _loadRatingsByEmail(email);
  }

  double _averageRating() {
    if (_ratings.isEmpty) return 0;
    double total = 0;
    for (var r in _ratings) {
      total += (r['rating'] ?? 0).toDouble();
    }
    return total / _ratings.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Ratings'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey.shade100,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Enter your email to view ratings',
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _emailController,
                        decoration: InputDecoration(
                          hintText: 'Your email',
                          prefixIcon: const Icon(Icons.email),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        keyboardType: TextInputType.emailAddress,
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _saveEmailAndLoad,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade700,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      ),
                      child: const Text('View'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_ratings.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Colors.amber.shade100,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 28),
                      const SizedBox(width: 8),
                      Text(
                        _averageRating().toStringAsFixed(1),
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  Text(
                    'Average Rating (${_ratings.length} reviews)',
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _ratings.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.star_outline, size: 64, color: Colors.grey.shade400),
                            const SizedBox(height: 16),
                            Text(
                              _savedEmail == null ? 'Enter your email above' : 'No ratings yet',
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                            ),
                            if (_savedEmail != null) ...[
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: () => _loadRatingsByEmail(_savedEmail!),
                                icon: const Icon(Icons.refresh),
                                label: const Text('Refresh'),
                              ),
                            ],
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => _loadRatingsByEmail(_savedEmail!),
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _ratings.length,
                          itemBuilder: (context, index) {
                            final rating = _ratings[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        CircleAvatar(
                                          backgroundColor: Colors.amber.shade100,
                                          child: Text(
                                            (rating['user_name'] ?? 'U')[0].toString().toUpperCase(),
                                            style: TextStyle(color: Colors.amber.shade700),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                rating['user_name'] ?? 'User',
                                                style: const TextStyle(fontWeight: FontWeight.bold),
                                              ),
                                              Row(
                                                children: List.generate(5, (i) {
                                                  return Icon(
                                                    i < (rating['rating'] ?? 0).toInt()
                                                        ? Icons.star
                                                        : Icons.star_border,
                                                    color: Colors.amber,
                                                    size: 16,
                                                  );
                                                }),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (rating['comment'] != null && rating['comment'].toString().isNotEmpty) ...[
                                      const SizedBox(height: 12),
                                      Text(
                                        rating['comment'],
                                        style: TextStyle(color: Colors.grey.shade700),
                                      ),
                                    ],
                                    const SizedBox(height: 8),
                                    Text(
                                      _formatDate(rating['created_at']),
                                      style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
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

  String _formatDate(dynamic date) {
    if (date == null) return '';
    try {
      DateTime d;
      if (date is String) {
        d = DateTime.parse(date);
      } else {
        d = date.toDate();
      }
      return '${d.day}/${d.month}/${d.year}';
    } catch (e) {
      return '';
    }
  }
}
