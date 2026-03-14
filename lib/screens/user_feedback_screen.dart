import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firebase_service.dart';

class UserFeedbackScreen extends StatefulWidget {
  const UserFeedbackScreen({super.key});

  @override
  State<UserFeedbackScreen> createState() => _UserFeedbackScreenState();
}

class _UserFeedbackScreenState extends State<UserFeedbackScreen> {
  final _messageController = TextEditingController();
  bool _isLoading = false;
  double _rating = 0;
  String? _selectedWorkerId;
  String? _selectedWorkerName;
  String? _selectedWorkerType;
  List<Map<String, dynamic>> _workers = [];
  List<Map<String, dynamic>> _coworkers = [];

  @override
  void initState() {
    super.initState();
    _loadWorkersAndCoWorkers();
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _loadWorkersAndCoWorkers() async {
    try {
      final workersSnapshot = await FirebaseFirestore.instance
          .collection('workers')
          .where('is_verified', isEqualTo: true)
          .get();

      final coworkersSnapshot = await FirebaseFirestore.instance
          .collection('coworkers')
          .get();

      List<Map<String, dynamic>> workersList = workersSnapshot.docs.map((d) {
        final data = d.data();
        return {
          'id': d.id,
          'name': data['name'] ?? 'Unknown',
          'type': 'worker',
        };
      }).toList();

      List<Map<String, dynamic>> coworkersList = coworkersSnapshot.docs.map((d) {
        final data = d.data();
        return {
          'id': d.id,
          'name': data['name'] ?? 'Unknown',
          'type': 'coworker',
        };
      }).toList();

      setState(() {
        _workers = workersList;
        _coworkers = coworkersList;
      });
    } catch (e) {
      debugPrint('Error loading workers: $e');
    }
  }

  List<Map<String, dynamic>> get _allPeople => [..._workers, ..._coworkers];

  Future<void> _submitFeedback() async {
    if (_selectedWorkerId == null || _messageController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a worker/co-worker and enter your feedback')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      await FirebaseService.submitFeedback(token, {
        'subject': 'Rating for $_selectedWorkerName',
        'message': _messageController.text,
        'worker_id': _selectedWorkerType == 'worker' ? _selectedWorkerId : null,
        'coworker_id': _selectedWorkerType == 'coworker' ? _selectedWorkerId : null,
      });

      await FirebaseService.submitRating(token, {
        'worker_id': _selectedWorkerType == 'worker' ? _selectedWorkerId : null,
        'coworker_id': _selectedWorkerType == 'coworker' ? _selectedWorkerId : null,
        'rating': _rating,
        'comment': _messageController.text,
        'user_id': token,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Feedback & Rating submitted'), backgroundColor: Colors.green),
        );
        _messageController.clear();
        setState(() {
          _rating = 0;
          _selectedWorkerId = null;
          _selectedWorkerName = null;
          _selectedWorkerType = null;
        });
      }
    } catch (e) {
      debugPrint('Error submitting feedback: $e');
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Give Feedback'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.star_rate, size: 64, color: Colors.amber.shade400),
            const SizedBox(height: 24),
            Text(
              'Rate Your Experience',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey.shade800),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),

            Text(
              'Select Worker/Co-Worker',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedWorkerId,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
              hint: const Text('Select a worker or co-worker'),
              items: _allPeople.map((person) {
                return DropdownMenuItem<String>(
                  value: person['id'],
                  child: Text('${person['name']} (${person['type']})'),
                );
              }).toList(),
              onChanged: (value) {
                final person = _allPeople.firstWhere((p) => p['id'] == value);
                setState(() {
                  _selectedWorkerId = value;
                  _selectedWorkerName = person['name'];
                  _selectedWorkerType = person['type'];
                });
              },
            ),
            const SizedBox(height: 24),

            Text(
              'Rating',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return IconButton(
                  icon: Icon(
                    index < _rating ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 40,
                  ),
                  onPressed: () {
                    setState(() {
                      _rating = (index + 1).toDouble();
                    });
                  },
                );
              }),
            ),
            Text(
              _rating == 0 ? 'Tap to rate' : '${_rating.toInt()} out of 5 stars',
              style: TextStyle(color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            Text(
              'Your Feedback',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _messageController,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.message),
                border: OutlineInputBorder(),
                hintText: 'Tell us about your experience...',
              ),
              maxLines: 5,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _submitFeedback,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade700,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Submit Feedback & Rating'),
            ),
          ],
        ),
      ),
    );
  }
}
