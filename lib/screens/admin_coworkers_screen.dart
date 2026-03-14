import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/coworker.dart';

class AdminCoWorkersScreen extends StatefulWidget {
  const AdminCoWorkersScreen({super.key});

  @override
  State<AdminCoWorkersScreen> createState() => _AdminCoWorkersScreenState();
}

class _AdminCoWorkersScreenState extends State<AdminCoWorkersScreen> {
  List<dynamic> _coworkers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCoWorkers();
  }

  Future<void> _loadCoWorkers() async {
    setState(() => _isLoading = true);
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('coworkers')
          .get();
      
      final coworkers = snapshot.docs.map((d) {
        final data = d.data() as Map<String, dynamic>;
        data['id'] = d.id;
        return data;
      }).toList();
      
      debugPrint('Co-workers loaded: ${coworkers.length}');
      setState(() {
        _coworkers = coworkers;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading co-workers: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleCoWorkerStatus(String coworkerId, bool activate) async {
    try {
      await FirebaseFirestore.instance
          .collection('coworkers')
          .doc(coworkerId)
          .update({'is_active': activate});
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(activate ? 'Co-worker activated' : 'Co-worker deactivated')),
        );
        _loadCoWorkers();
      }
    } catch (e) {
      debugPrint('Error updating coworker: $e');
    }
  }

  Future<void> _deleteCoWorker(String coworkerId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Co-Worker'),
        content: const Text('Are you sure you want to delete this co-worker?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await FirebaseFirestore.instance
            .collection('coworkers')
            .doc(coworkerId)
            .delete();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Co-worker deleted'), backgroundColor: Colors.red),
          );
          _loadCoWorkers();
        }
      } catch (e) {
        debugPrint('Error deleting coworker: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Co-Workers'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _coworkers.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.group_outlined,
                          size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      Text(
                        'No co-workers found',
                        style: TextStyle(
                            color: Colors.grey.shade600, fontSize: 16),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadCoWorkers,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _coworkers.length,
                    itemBuilder: (context, index) {
                      try {
                        final coworker = CoWorker.fromJson(_coworkers[index]);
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
                                      child: Text(
                                        coworker.name.isNotEmpty
                                            ? coworker.name[0].toUpperCase()
                                            : 'C',
                                        style: TextStyle(
                                            color: Colors.purple.shade700),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            coworker.name.isNotEmpty ? coworker.name : 'Unknown',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                          Text(
                                            coworker.isActive
                                                ? 'Active'
                                                : 'Inactive',
                                            style: TextStyle(
                                              color: coworker.isActive
                                                  ? Colors.green
                                                  : Colors.red,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Icon(Icons.email,
                                        size: 16, color: Colors.grey.shade600),
                                    const SizedBox(width: 8),
                                    Expanded(child: Text(coworker.email.isNotEmpty ? coworker.email : 'N/A')),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(Icons.phone,
                                        size: 16, color: Colors.grey.shade600),
                                    const SizedBox(width: 8),
                                    Text(coworker.phone.isNotEmpty ? coworker.phone : 'N/A'),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(Icons.work,
                                        size: 16, color: Colors.grey.shade600),
                                    const SizedBox(width: 8),
                                    Text('Worker ID: ${coworker.workerId}'),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () => _toggleCoWorkerStatus(coworker.id, !coworker.isActive),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: coworker.isActive ? Colors.orange : Colors.green,
                                        ),
                                        child: Text(coworker.isActive ? 'Deactivate' : 'Activate'),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    IconButton(
                                      onPressed: () => _deleteCoWorker(coworker.id),
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      tooltip: 'Delete Co-Worker',
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      } catch (e) {
                        debugPrint('Error rendering coworker at index $index: $e');
                        return const SizedBox.shrink();
                      }
                    },
                  ),
                ),
    );
  }
}
