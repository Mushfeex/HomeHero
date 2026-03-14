import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class FirebaseService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static User? get currentUser => _auth.currentUser;

  static Future<Map<String, dynamic>?> login(
      String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (cred.user != null) {
        final doc = await _db.collection('users').doc(cred.user!.uid).get();
        if (doc.exists) {
          return {
            'access': cred.user!.uid,
            'role': doc.data()?['role'] ?? 'user',
            'user_id': cred.user!.uid,
          };
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<bool> signup(
      String email, String password, String role, String name) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (cred.user != null) {
        await _db.collection('users').doc(cred.user!.uid).set({
          'email': email,
          'name': name,
          'role': role,
          'created_at': DateTime.now(),
          'is_active': true,
          'credit_points': 0,
          'phone': '',
          'address': '',
        });
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  static Future<List<dynamic>> getCoWorkerPaymentsByEmail(String email) async {
    final snapshot = await _db
        .collection('payments')
        .where('coworker_email', isEqualTo: email)
        .orderBy('created_at', descending: true)
        .get();
    return snapshot.docs.map((d) {
      final data = d.data() as Map<String, dynamic>;
      data['id'] = d.id;
      return data;
    }).toList();
  }

  static Future<List<dynamic>> getPaymentDetails(String token) async {
    final snapshot = await _db
        .collection('payments')
        .where('worker_id', isEqualTo: token)
        .orderBy('created_at', descending: true)
        .get();
    var payments = snapshot.docs.map((d) {
      final data = d.data() as Map<String, dynamic>;
      data['id'] = d.id;
      return data;
    }).toList();
    
    for (var payment in payments) {
      if (payment['request_id'] != null) {
        try {
          final requestDoc = await _db.collection('requests').doc(payment['request_id']).get();
          if (requestDoc.exists) {
            payment['service_name'] = requestDoc.data()?['service_name'];
            payment['user_name'] = requestDoc.data()?['user_name'];
          }
        } catch (e) {
          debugPrint('Error getting request details: $e');
        }
      }
    }
    return payments;
  }

  static Future<bool> payCoworkerWithDetails(
      String token, String coworkerEmail, double amount, String serviceName) async {
    try {
      await _db.collection('payments').add({
        'coworker_email': coworkerEmail,
        'worker_id': token,
        'amount': amount,
        'service_name': serviceName,
        'type': 'payout',
        'status': 'paid',
        'created_at': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      debugPrint('Error paying coworker: $e');
      return false;
    }
  }

  static Future<List<dynamic>> getCoWorkers(String token) async {
    final snapshot = await _db
        .collection('coworkers')
        .where('worker_id', isEqualTo: token)
        .get();
    return snapshot.docs.map((d) {
      final data = d.data() as Map<String, dynamic>;
      data['id'] = d.id;
      return data;
    }).toList();
  }

  static Future<bool> addCoWorker(String token, Map<String, dynamic> data) async {
    try {
      await _db.collection('coworkers').add({
        ...data,
        'worker_id': token,
        'created_at': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      debugPrint('Error adding coworker: $e');
      return false;
    }
  }

  static Future<bool> removeCoWorker(String token, String coworkerId) async {
    try {
      await _db.collection('coworkers').doc(coworkerId).delete();
      return true;
    } catch (e) {
      debugPrint('Error removing coworker: $e');
      return false;
    }
  }

  static Future<bool> assignCoWorker(
      String token, String requestId, String coworkerId, String coworkerEmail) async {
    try {
      await _db.collection('requests').doc(requestId).update({
        'coworker_id': coworkerId,
        'coworker_email': coworkerEmail,
        'status': 'accepted',
      });
      return true;
    } catch (e) {
      debugPrint('Error assigning coworker: $e');
      return false;
    }
  }

  static Future<bool> submitRating(
      String token, Map<String, dynamic> data) async {
    try {
      await _db.collection('ratings').add({
        ...data,
        'created_at': DateTime.now(),
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<List<dynamic>> getWorkerRatings(String token) async {
    try {
      final snapshot = await _db
          .collection('ratings')
          .where('worker_id', isEqualTo: token)
          .get();
      return snapshot.docs.map((d) {
        final data = d.data() as Map<String, dynamic>;
        data['id'] = d.id;
        return data;
      }).toList();
    } catch (e) {
      debugPrint('Error getting worker ratings: $e');
      return [];
    }
  }

  static Future<List<dynamic>> getCoworkerRatingsByEmail(String email) async {
    try {
      final snapshot = await _db
          .collection('ratings')
          .where('coworker_id', isEqualTo: email)
          .get();
      return snapshot.docs.map((d) {
        final data = d.data() as Map<String, dynamic>;
        data['id'] = d.id;
        return data;
      }).toList();
    } catch (e) {
      debugPrint('Error getting coworker ratings: $e');
      return [];
    }
  }

  static Future<List<dynamic>> getAllRatingsForCoworker(String email) async {
    try {
      final snapshot = await _db.collection('ratings').get();
      return snapshot.docs
          .where((d) {
            final data = d.data();
            final coworkerId = data['coworker_id']?.toString() ?? '';
            final workerName = data['worker_name']?.toString().toLowerCase() ?? '';
            return coworkerId == email || workerName.contains('co-worker') || workerName.contains('coworker');
          })
          .map((d) {
        final data = d.data() as Map<String, dynamic>;
        data['id'] = d.id;
        return data;
      }).toList();
    } catch (e) {
      debugPrint('Error getting all ratings for coworker: $e');
      return [];
    }
  }

  static Future<List<dynamic>> getAllRatings(String token) async {
    final snapshot =
        await _db.collection('ratings').orderBy('created_at', descending: true).get();
    return snapshot.docs.map((d) {
      final data = d.data() as Map<String, dynamic>;
      data['id'] = d.id;
      return data;
    }).toList();
  }

  static Future<bool> submitFeedback(
      String token, Map<String, dynamic> data) async {
    try {
      await _db.collection('feedback').add({
        ...data,
        'user_id': token,
        'created_at': DateTime.now(),
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<List<dynamic>> getNearbyWorkers(
      String token, String service, double lat, double lng) async {
    try {
      debugPrint('getNearbyWorkers called - service: $service');
      final snapshot = await _db
          .collection('workers')
          .where('is_verified', isEqualTo: true)
          .get();
      debugPrint('Found ${snapshot.docs.length} verified workers');
      var workers = snapshot.docs.map((d) {
        final data = d.data() as Map<String, dynamic>;
        data['id'] = d.id;
        return data;
      }).toList();
      
      if (service.isNotEmpty && service != 'All') {
        workers = workers.where((w) => 
          (w['service_type'] ?? '').toString().toLowerCase() == service.toLowerCase()
        ).toList();
        debugPrint('After filter: ${workers.length} workers');
      }
      return workers;
    } catch (e) {
      debugPrint('Error getNearbyWorkers: $e');
      return [];
    }
  }

  static Future<List<dynamic>> getTopRatedWorkers(
      String token, String service) async {
    try {
      final snapshot = await _db
          .collection('workers')
          .where('is_verified', isEqualTo: true)
          .get();
      var workers = snapshot.docs.map((d) {
        final data = d.data() as Map<String, dynamic>;
        data['id'] = d.id;
        return data;
      }).toList();
      
      if (service.isNotEmpty && service != 'All') {
        workers = workers.where((w) => 
          (w['service_type'] ?? '').toString().toLowerCase() == service.toLowerCase()
        ).toList();
      }
      
      workers.sort((a, b) {
        final aRating = (a['rating'] ?? 0.0).toDouble();
        final bRating = (b['rating'] ?? 0.0).toDouble();
        return bRating.compareTo(aRating);
      });
      
      return workers;
    } catch (e) {
      debugPrint('Error getTopRatedWorkers: $e');
      return [];
    }
  }

  static Future<List<dynamic>> getPaymentHistory(String token) async {
    try {
      final snapshot = await _db
          .collection('payments')
          .where('user_id', isEqualTo: token)
          .orderBy('created_at', descending: true)
          .get();
      return snapshot.docs.map((d) {
        final data = d.data() as Map<String, dynamic>;
        data['id'] = d.id;
        return data;
      }).toList();
    } catch (e) {
      debugPrint('Error getting payment history: $e');
      return [];
    }
  }

  static Future<bool> createRequest(
      String token, Map<String, dynamic> data) async {
    try {
      debugPrint('Creating request with token: $token, data: $data');
      
      final amount = (data['amount'] ?? 0).toDouble();
      final paymentMethod = data['payment_method'] ?? 'online';
      
      if (paymentMethod == 'credit' || paymentMethod == 'credit_points') {
        final currentPoints = await getCreditPoints(token);
        if (currentPoints < amount) {
          debugPrint('Insufficient credit points: $currentPoints < $amount');
          return false;
        }
        await _db.collection('users').doc(token).update({
          'credit_points': FieldValue.increment(-amount),
        });
        
        await _db.collection('payments').add({
          'user_id': token,
          'worker_id': data['worker_id'],
          'service_id': data['service_id'],
          'request_id': null,
          'amount': amount,
          'type': 'debit',
          'status': 'completed',
          'payment_method': 'credit_points',
          'description': 'Payment for ${data['service_name']}',
          'created_at': FieldValue.serverTimestamp(),
        });
      }
      
      final requestData = {
        ...data,
        'user_id': token,
        'payment_status': paymentMethod == 'credit' || paymentMethod == 'credit_points' ? 'paid' : 'pending',
        'created_at': FieldValue.serverTimestamp(),
      };
      debugPrint('Saving request with user_id: $token');
      await _db.collection('requests').add(requestData);
      return true;
    } catch (e) {
      debugPrint('Error creating request: $e');
      return false;
    }
  }

  static Future<List<dynamic>> getAllFeedback(String token) async {
    final snapshot =
        await _db.collection('feedback').orderBy('created_at', descending: true).get();
    return snapshot.docs.map((d) {
      final data = d.data() as Map<String, dynamic>;
      data['id'] = d.id;
      return data;
    }).toList();
  }

  static Future<List<Map<String, dynamic>>> getAllUsers(String token) async {
    try {
      final snapshot = await _db.collection('users').get();
      return snapshot.docs
          .where((d) {
            final role = d.data()['role']?.toString().toLowerCase();
            return role != 'coworker' && role != 'worker' && role != '' && role != 'null' && role != null;
          })
          .map((d) {
        final map = Map<String, dynamic>.from(d.data() as Map);
        map['id'] = d.id;
        return map;
      }).toList();
    } catch (e) {
      debugPrint('Error getting users: $e');
      return [];
    }
  }

  static Future<int> getCreditPoints(String token) async {
    final doc = await _db.collection('users').doc(token).get();
    return doc.data()?['credit_points'] ?? 0;
  }

  static Future<bool> addCreditPoints(String token, int points) async {
    try {
      final doc = await _db.collection('users').doc(token).get();
      final current = doc.data()?['credit_points'] ?? 0;
      await _db.collection('users').doc(token).update({
        'credit_points': current + points,
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> createWorker(
      String token, Map<String, dynamic> data) async {
    try {
      await _db.collection('workers').doc(token).set({
        ...data,
        'user_id': token,
        'created_at': DateTime.now(),
        'is_verified': false,
        'is_blocked': false,
        'rating': 0.0,
        'total_jobs': 0,
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<Map<String, dynamic>?> getProfile(String token) async {
    try {
      final doc = await _db.collection('users').doc(token).get();
      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      debugPrint('Error getting profile: $e');
      return null;
    }
  }

  static Future<bool> updateProfile(String token, Map<String, dynamic> data) async {
    try {
      await _db.collection('users').doc(token).update(data);
      return true;
    } catch (e) {
      debugPrint('Error updating profile: $e');
      return false;
    }
  }

  static Future<Map<String, dynamic>?> getWorkerProfile(String token) async {
    try {
      final doc = await _db.collection('workers').doc(token).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }
      return null;
    } catch (e) {
      debugPrint('Error getting worker profile: $e');
      return null;
    }
  }

  static Future<bool> updateWorkerProfile(String token, Map<String, dynamic> data) async {
    try {
      await _db.collection('workers').doc(token).update(data);
      return true;
    } catch (e) {
      debugPrint('Error updating worker profile: $e');
      return false;
    }
  }

  static Future<bool> changePassword(String token, String newPassword) async {
    try {
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<List<dynamic>> getCategories(String token) async {
    try {
      final snapshot = await _db.collection('categories').get();
      return snapshot.docs.map((d) => d.data()).toList();
    } catch (e) {
      debugPrint('Error getting categories: $e');
      return [];
    }
  }

  static Future<List<Map<String, dynamic>>> getServices(String token, {String? category}) async {
    try {
      QuerySnapshot snapshot;
      if (category != null && category.isNotEmpty) {
        snapshot = await _db.collection('services').where('category', isEqualTo: category).get();
      } else {
        snapshot = await _db.collection('services').get();
      }
      return snapshot.docs.map((d) {
        final map = Map<String, dynamic>.from(d.data() as Map);
        map['id'] = d.id;
        return map;
      }).toList();
    } catch (e) {
      debugPrint('Error getting services: $e');
      return [];
    }
  }

  static Future<bool> createService(String token, Map<String, dynamic> data) async {
    try {
      await _db.collection('services').add({
        ...data,
        'worker_id': token,
        'created_at': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      debugPrint('Error creating service: $e');
      return false;
    }
  }

  static Future<bool> updateService(String token, String serviceId, Map<String, dynamic> data) async {
    try {
      await _db.collection('services').doc(serviceId).update(data);
      return true;
    } catch (e) {
      debugPrint('Error updating service: $e');
      return false;
    }
  }

  static Future<bool> deleteService(String token, String serviceId) async {
    try {
      await _db.collection('services').doc(serviceId).delete();
      return true;
    } catch (e) {
      debugPrint('Error deleting service: $e');
      return false;
    }
  }

  static Future<bool> adminUpdateService(String token, String serviceId, Map<String, dynamic> data) async {
    return updateService(token, serviceId, data);
  }

  static Future<bool> adminDeleteService(String token, String serviceId) async {
    return deleteService(token, serviceId);
  }

  static Future<List<dynamic>> getPendingWorkers(String token) async {
    try {
      final snapshot = await _db.collection('workers').where('is_verified', isEqualTo: false).get();
      return snapshot.docs.map((d) {
        final data = d.data() as Map<String, dynamic>;
        data['id'] = d.id;
        return data;
      }).toList();
    } catch (e) {
      debugPrint('Error getting pending workers: $e');
      return [];
    }
  }

  static Future<List<dynamic>> getVerifiedWorkers(String token) async {
    try {
      final snapshot = await _db.collection('workers').where('is_verified', isEqualTo: true).get();
      return snapshot.docs.map((d) {
        final data = d.data() as Map<String, dynamic>;
        data['id'] = d.id;
        return data;
      }).toList();
    } catch (e) {
      debugPrint('Error getting verified workers: $e');
      return [];
    }
  }

  static Future<bool> verifyWorker(String token, String workerId) async {
    try {
      await _db.collection('workers').doc(workerId).update({'is_verified': true});
      return true;
    } catch (e) {
      debugPrint('Error verifying worker: $e');
      return false;
    }
  }

  static Future<bool> blockWorker(String token, String workerId) async {
    try {
      await _db.collection('workers').doc(workerId).update({'is_blocked': true});
      return true;
    } catch (e) {
      debugPrint('Error blocking worker: $e');
      return false;
    }
  }

  static Future<bool> unblockWorker(String token, String workerId) async {
    try {
      await _db.collection('workers').doc(workerId).update({'is_blocked': false});
      return true;
    } catch (e) {
      debugPrint('Error unblocking worker: $e');
      return false;
    }
  }

  static Future<bool> deleteWorker(String token, String workerId) async {
    try {
      await _db.collection('workers').doc(workerId).delete();
      return true;
    } catch (e) {
      debugPrint('Error deleting worker: $e');
      return false;
    }
  }

  static Future<List<dynamic>> getUserRequests(String token) async {
    try {
      debugPrint('getUserRequests called with token: $token');
      
      if (token.isEmpty) {
        debugPrint('Token is empty!');
        return [];
      }
      
      final snapshot = await _db.collection('requests').where('user_id', isEqualTo: token).get();
      debugPrint('Found ${snapshot.docs.length} requests for user');
      
      var results = snapshot.docs.map((d) {
        final data = d.data() as Map<String, dynamic>;
        data['id'] = d.id;
        return data;
      }).toList();
      
      results.sort((a, b) {
        final aDate = a['created_at'];
        final bDate = b['created_at'];
        if (aDate == null) return 1;
        if (bDate == null) return -1;
        try {
          final aTime = aDate is DateTime ? aDate : aDate.toDate();
          final bTime = bDate is DateTime ? bDate : bDate.toDate();
          return bTime.compareTo(aTime);
        } catch (e) {
          return 0;
        }
      });
      
      return results;
    } catch (e) {
      debugPrint('Error getting user requests: $e');
      return [];
    }
  }

  static Future<List<dynamic>> getWorkerRequests(String token) async {
    try {
      final snapshot = await _db.collection('requests').where('worker_id', isEqualTo: token).get();
      var results = snapshot.docs.map((d) {
        final data = d.data() as Map<String, dynamic>;
        data['id'] = d.id;
        return data;
      }).toList();
      results.sort((a, b) {
        final aDate = a['created_at'];
        final bDate = b['created_at'];
        if (aDate == null) return 1;
        if (bDate == null) return -1;
        try {
          final aTime = aDate is DateTime ? aDate : aDate.toDate();
          final bTime = bDate is DateTime ? bDate : bDate.toDate();
          return bTime.compareTo(aTime);
        } catch (e) { return 0; }
      });
      return results;
    } catch (e) {
      debugPrint('Error getting worker requests: $e');
      return [];
    }
  }

  static Future<List<dynamic>> getCoWorkerRequestsByEmail(String email) async {
    try {
      final snapshot = await _db.collection('requests').where('coworker_email', isEqualTo: email).get();
      var results = snapshot.docs.map((d) {
        final data = d.data() as Map<String, dynamic>;
        data['id'] = d.id;
        return data;
      }).toList();
      results.sort((a, b) {
        final aDate = a['created_at'];
        final bDate = b['created_at'];
        if (aDate == null) return 1;
        if (bDate == null) return -1;
        try {
          final aTime = aDate is DateTime ? aDate : aDate.toDate();
          final bTime = bDate is DateTime ? bDate : bDate.toDate();
          return bTime.compareTo(aTime);
        } catch (e) { return 0; }
      });
      return results;
    } catch (e) {
      debugPrint('Error getting coworker requests: $e');
      return [];
    }
  }

  static Future<List<dynamic>> getTodaysRequests(String token) async {
    try {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      
      final snapshot = await _db.collection('requests')
          .where('worker_id', isEqualTo: token)
          .get();
      
      var results = snapshot.docs.map((d) {
        final data = d.data() as Map<String, dynamic>;
        data['id'] = d.id;
        return data;
      }).toList();
      
      results = results.where((r) {
        try {
          final scheduledDate = r['scheduled_date'];
          if (scheduledDate == null) return false;
          DateTime date;
          if (scheduledDate is String) {
            date = DateTime.parse(scheduledDate);
          } else if (scheduledDate is DateTime) {
            date = scheduledDate;
          } else {
            date = scheduledDate.toDate();
          }
          return date.isAfter(startOfDay.subtract(const Duration(days: 1))) && 
                 date.isBefore(startOfDay.add(const Duration(days: 1)));
        } catch (e) {
          return false;
        }
      }).toList();
      
      results.sort((a, b) {
        final aDate = a['scheduled_date'];
        final bDate = b['scheduled_date'];
        if (aDate == null) return 1;
        if (bDate == null) return -1;
        try {
          final aTime = aDate is DateTime ? aDate : aDate.toDate();
          final bTime = bDate is DateTime ? bDate : bDate.toDate();
          return aTime.compareTo(bTime);
        } catch (e) { return 0; }
      });
      
      return results;
    } catch (e) {
      debugPrint('Error getting today requests: $e');
      return [];
    }
  }

  static Future<bool> updateRequestStatus(String token, String requestId, String status) async {
    try {
      debugPrint('Updating request $requestId to status: $status');
      
      final updateData = <String, dynamic>{'status': status};
      
      if (status == 'completed') {
        updateData['completed_at'] = FieldValue.serverTimestamp();
        
        final requestDoc = await _db.collection('requests').doc(requestId).get();
        if (requestDoc.exists) {
          final workerId = requestDoc.data()?['worker_id'];
          if (workerId != null) {
            await _db.collection('workers').doc(workerId).update({
              'total_jobs': FieldValue.increment(1),
            });
            debugPrint('Incremented total_jobs for worker $workerId');
          }
        }
      }
      
      await _db.collection('requests').doc(requestId).update(updateData);
      debugPrint('Request status updated successfully');
      return true;
    } catch (e) {
      debugPrint('Error updating request status: $e');
      return false;
    }
  }

  static Future<List<Map<String, dynamic>>> getWorkerServices(String token) async {
    try {
      final snapshot = await _db.collection('services').where('worker_id', isEqualTo: token).get();
      return snapshot.docs.map((d) {
        final map = Map<String, dynamic>.from(d.data() as Map);
        map['id'] = d.id;
        return map;
      }).toList();
    } catch (e) {
      debugPrint('Error getting worker services: $e');
      return [];
    }
  }
}
