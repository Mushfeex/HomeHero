import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firebase_service.dart';
import '../models/feedback.dart' as models;

class AdminFeedbackScreen extends StatefulWidget {
  const AdminFeedbackScreen({super.key});

  @override
  State<AdminFeedbackScreen> createState() => _AdminFeedbackScreenState();
}

class _AdminFeedbackScreenState extends State<AdminFeedbackScreen> {
  List<dynamic> _feedbacks = [];
  bool _isLoading = true;
  Map<String, Map<String, dynamic>?> _userCache = {};
  Map<String, Map<String, dynamic>?> _workerCache = {};

  @override
  void initState() {
    super.initState();
    _loadFeedbacks();
  }

  Future<void> _loadFeedbacks() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final feedbacks = await FirebaseService.getAllFeedback(token);
      
      for (var f in feedbacks) {
        final userId = f['user_id']?.toString();
        final workerId = f['worker_id']?.toString();
        final coworkerId = f['coworker_id']?.toString();
        
        if (userId != null && !_userCache.containsKey(userId)) {
          try {
            final userDoc = await FirebaseFirestore.instance.collection('users').doc(userId).get();
            if (userDoc.exists) {
              _userCache[userId] = userDoc.data();
            }
          } catch (e) {}
        }
        
        if (workerId != null && workerId.isNotEmpty && !_workerCache.containsKey(workerId)) {
          try {
            final workerDoc = await FirebaseFirestore.instance.collection('workers').doc(workerId).get();
            if (workerDoc.exists) {
              _workerCache[workerId] = workerDoc.data();
            }
          } catch (e) {}
        }
        
        if (coworkerId != null && coworkerId.isNotEmpty && !_workerCache.containsKey(coworkerId)) {
          try {
            final coworkerDoc = await FirebaseFirestore.instance.collection('coworkers').doc(coworkerId).get();
            if (coworkerDoc.exists) {
              _workerCache[coworkerId] = coworkerDoc.data();
            }
          } catch (e) {}
        }
      }
      
      setState(() {
        _feedbacks = feedbacks;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading feedbacks: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Feedback'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _feedbacks.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.feedback_outlined,
                          size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      Text('No feedback yet',
                          style: TextStyle(
                              color: Colors.grey.shade600, fontSize: 16)),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadFeedbacks,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _feedbacks.length,
                    itemBuilder: (context, index) {
                      final feedback = models.Feedback.fromJson(_feedbacks[index]);
                      final userData = _userCache[feedback.userId];
                      final workerData = feedback.workerId != null ? _workerCache[feedback.workerId] : null;
                      final coworkerData = feedback.workerId != null ? _workerCache[feedback.workerId] : null;
                      
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: Colors.purple.shade100,
                                    child: Icon(Icons.feedback,
                                        color: Colors.purple.shade700),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      feedback.subject,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              
                              if (userData != null) ...[
                                Row(
                                  children: [
                                    Icon(Icons.person, size: 16, color: Colors.blue.shade700),
                                    const SizedBox(width: 8),
                                    Text(
                                      'From: ${userData['name'] ?? 'Unknown User'}',
                                      style: TextStyle(color: Colors.blue.shade700, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                              ],
                              
                              if (workerData != null || coworkerData != null) ...[
                                Row(
                                  children: [
                                    Icon(Icons.build, size: 16, color: Colors.green.shade700),
                                    const SizedBox(width: 8),
                                    Text(
                                      'For: ${workerData?['name'] ?? coworkerData?['name'] ?? 'Unknown Worker'}',
                                      style: TextStyle(color: Colors.green.shade700, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                              ],
                              
                              const SizedBox(height: 8),
                              Text(
                                feedback.message,
                                style: TextStyle(color: Colors.grey.shade700),
                              ),
                              if (feedback.response != null &&
                                  feedback.response!.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                        color: Colors.green.shade200),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Response:',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.green.shade700,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(feedback.response!),
                                    ],
                                  ),
                                ),
                              ],
                              const SizedBox(height: 8),
                              Text(
                                _formatDate(feedback.createdAt),
                                style: TextStyle(
                                    color: Colors.grey.shade500, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
