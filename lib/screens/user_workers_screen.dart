import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firebase_service.dart';
import '../models/worker.dart';
import '../models/service.dart';
import 'user_book_service_screen.dart';

class UserWorkersScreen extends StatefulWidget {
  final String? initialCategory;
  const UserWorkersScreen({super.key, this.initialCategory});

  @override
  State<UserWorkersScreen> createState() => _UserWorkersScreenState();
}

class _UserWorkersScreenState extends State<UserWorkersScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<dynamic> _nearbyWorkers = [];
  List<dynamic> _topRatedWorkers = [];
  List<dynamic> _categories = [];
  bool _isLoading = true;
  String _selectedService = 'All';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _selectedService = widget.initialCategory ?? 'All';
    _loadCategories();
    _loadWorkers();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final categories = await FirebaseService.getCategories(token);
      if (categories.isNotEmpty) {
        setState(() {
          _categories = [{'name': 'All'}, ...categories];
        });
      } else {
        setState(() {
          _categories = [
            {'name': 'All'},
            {'name': 'Plumbing'},
            {'name': 'Electrical'},
            {'name': 'Carpentry'},
            {'name': 'Cleaning'},
            {'name': 'Painting'},
            {'name': 'Painter'},
          ];
        });
      }
    } catch (e) {
      setState(() {
        _categories = [
          {'name': 'All'},
          {'name': 'Plumbing'},
          {'name': 'Electrical'},
          {'name': 'Carpentry'},
          {'name': 'Cleaning'},
          {'name': 'Painting'},
          {'name': 'Painter'},
        ];
      });
    }
  }

  Future<void> _loadWorkers() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final nearby = await FirebaseService.getNearbyWorkers(token, _selectedService, 0.0, 0.0);
      final topRated = await FirebaseService.getTopRatedWorkers(token, _selectedService);
      
      debugPrint('Selected service: $_selectedService');
      debugPrint('Nearby workers: ${nearby.length}');
      debugPrint('Top rated workers: ${topRated.length}');
      if (nearby.isNotEmpty) {
        debugPrint('First worker: ${nearby.first}');
      }
      
      setState(() {
        _nearbyWorkers = nearby;
        _topRatedWorkers = topRated;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading workers: $e');
      setState(() {
        _nearbyWorkers = [];
        _topRatedWorkers = [];
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Find Workers'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey.shade100,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _categories.map((c) {
                  final name = c['name'] ?? c.toString();
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(name),
                      selected: _selectedService == name,
                      selectedColor: Colors.blue.shade200,
                      onSelected: (_) {
                        setState(() => _selectedService = name);
                        _loadWorkers();
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _buildWorkerList(_nearbyWorkers, 'Nearby'),
                      _buildWorkerList(_topRatedWorkers, 'Top Rated'),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkerList(List<dynamic> workers, String title) {
    if (workers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_search, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text('No workers found for $_selectedService', style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadWorkers,
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh'),
            ),
          ],
        ),
      );
    }
    
    return RefreshIndicator(
      onRefresh: _loadWorkers,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: workers.length,
        itemBuilder: (context, index) {
          final worker = Worker.fromJson(workers[index]);
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.green.shade100,
                        radius: 30,
                        child: Text(
                          worker.name.isNotEmpty ? worker.name[0].toUpperCase() : 'W',
                          style: TextStyle(color: Colors.green.shade700, fontSize: 24),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(worker.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                if (worker.isVerified) ...[
                                  const SizedBox(width: 8),
                                  Icon(Icons.verified, color: Colors.blue.shade700, size: 18),
                                ],
                              ],
                            ),
                            Text(worker.serviceType, style: TextStyle(color: Colors.grey.shade600)),
                            Row(
                              children: [
                                const Icon(Icons.star, color: Colors.amber, size: 16),
                                const SizedBox(width: 4),
                                Text('${worker.rating.toStringAsFixed(1)} (${worker.totalJobs} jobs)'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 16, color: Colors.grey.shade600),
                      const SizedBox(width: 8),
                      Expanded(child: Text(worker.address)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.phone, size: 16, color: Colors.grey.shade600),
                      const SizedBox(width: 8),
                      Text(worker.phone),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => UserBookServiceScreen(worker: worker))),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade700),
                      child: const Text('Book Now', style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
