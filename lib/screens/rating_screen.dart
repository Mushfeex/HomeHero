import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firebase_service.dart';
import '../models/rating.dart';

class RatingScreen extends StatefulWidget {
  const RatingScreen({super.key});

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  List<dynamic> _ratings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRatings();
  }

  Future<void> _loadRatings() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final ratings = await FirebaseService.getAllRatings(token);
      setState(() {
        _ratings = ratings;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Ratings'), backgroundColor: Colors.blue.shade700, foregroundColor: Colors.white),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _ratings.isEmpty
              ? const Center(child: Text('No ratings yet'))
              : ListView.builder(
                  itemCount: _ratings.length,
                  itemBuilder: (context, index) {
                    final rating = Rating.fromJson(_ratings[index]);
                    return Card(
                      margin: const EdgeInsets.all(10),
                      child: ListTile(
                        title: Text(rating.workerName.isNotEmpty ? rating.workerName : 'Unknown'),
                        subtitle: Text(rating.comment ?? ''),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(
                            rating.rating.round(),
                            (_) => const Icon(Icons.star, color: Colors.amber),
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
