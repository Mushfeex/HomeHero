import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "http://10.0.2.2:8000/api";

  static Map<String, String> _headers(String token) => {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      };

  static Future<Map<String, dynamic>?> login(
      String username, String password) async {
    final response = await http.post(
      Uri.parse("$baseUrl/login/"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"username": username, "password": password}),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return null;
  }

  static Future<bool> signup(
      String username, String email, String password, String role) async {
    final response = await http.post(
      Uri.parse("$baseUrl/signup/"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "username": username,
        "email": email,
        "password": password,
        "role": role,
      }),
    );
    return response.statusCode == 200;
  }

  static Future<Map<String, dynamic>?> getProfile(String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/profile/"),
      headers: _headers(token),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return null;
  }

  static Future<bool> updateProfile(
      String token, Map<String, dynamic> data) async {
    final response = await http.patch(
      Uri.parse("$baseUrl/profile/"),
      headers: _headers(token),
      body: jsonEncode(data),
    );
    return response.statusCode == 200;
  }

  static Future<bool> changePassword(
      String token, String oldPassword, String newPassword) async {
    final response = await http.post(
      Uri.parse("$baseUrl/change-password/"),
      headers: _headers(token),
      body: jsonEncode({
        "old_password": oldPassword,
        "new_password": newPassword,
      }),
    );
    return response.statusCode == 200;
  }

  static Future<List<dynamic>> getCategories(String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/categories/"),
      headers: _headers(token),
    );
    return jsonDecode(response.body);
  }

  static Future<List<dynamic>> getServices(
      String token, {String? category}) async {
    final uri = category != null
        ? Uri.parse("$baseUrl/services/?category=$category")
        : Uri.parse("$baseUrl/services/");
    final response = await http.get(uri, headers: _headers(token));
    return jsonDecode(response.body);
  }

  static Future<List<dynamic>> getNearbyWorkers(
      String token, String service, double lat, double lng) async {
    final response = await http.get(
      Uri.parse(
          "$baseUrl/workers/nearby/?service=$service&lat=$lat&lng=$lng"),
      headers: _headers(token),
    );
    return jsonDecode(response.body);
  }

  static Future<List<dynamic>> getTopRatedWorkers(
      String token, String service) async {
    final response = await http.get(
      Uri.parse("$baseUrl/workers/top-rated/?service=$service"),
      headers: _headers(token),
    );
    return jsonDecode(response.body);
  }

  static Future<List<dynamic>> getAllWorkers(String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/workers/"),
      headers: _headers(token),
    );
    return jsonDecode(response.body);
  }

  static Future<List<dynamic>> getVerifiedWorkers(String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/workers/verified/"),
      headers: _headers(token),
    );
    return jsonDecode(response.body);
  }

  static Future<List<dynamic>> getPendingWorkers(String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/workers/pending/"),
      headers: _headers(token),
    );
    return jsonDecode(response.body);
  }

  static Future<bool> verifyWorker(String token, int workerId) async {
    final response = await http.post(
      Uri.parse("$baseUrl/workers/$workerId/verify/"),
      headers: _headers(token),
    );
    return response.statusCode == 200;
  }

  static Future<bool> blockWorker(String token, int workerId) async {
    final response = await http.post(
      Uri.parse("$baseUrl/workers/$workerId/block/"),
      headers: _headers(token),
    );
    return response.statusCode == 200;
  }

  static Future<bool> unblockWorker(String token, int workerId) async {
    final response = await http.post(
      Uri.parse("$baseUrl/workers/$workerId/unblock/"),
      headers: _headers(token),
    );
    return response.statusCode == 200;
  }

  static Future<bool> createService(
      String token, Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse("$baseUrl/services/"),
      headers: _headers(token),
      body: jsonEncode(data),
    );
    return response.statusCode == 201;
  }

  static Future<bool> updateService(
      String token, int serviceId, Map<String, dynamic> data) async {
    final response = await http.patch(
      Uri.parse("$baseUrl/services/$serviceId/"),
      headers: _headers(token),
      body: jsonEncode(data),
    );
    return response.statusCode == 200;
  }

  static Future<bool> deleteService(String token, int serviceId) async {
    final response = await http.delete(
      Uri.parse("$baseUrl/services/$serviceId/"),
      headers: _headers(token),
    );
    return response.statusCode == 204;
  }

  static Future<bool> createRequest(
      String token, Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse("$baseUrl/requests/"),
      headers: _headers(token),
      body: jsonEncode(data),
    );
    return response.statusCode == 201;
  }

  static Future<List<dynamic>> getUserRequests(String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/requests/user/"),
      headers: _headers(token),
    );
    final decoded = jsonDecode(response.body);
    return decoded is Map && decoded.containsKey("results")
        ? decoded["results"]
        : decoded;
  }

  static Future<List<dynamic>> getWorkerRequests(String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/requests/worker/"),
      headers: _headers(token),
    );
    final decoded = jsonDecode(response.body);
    return decoded is Map && decoded.containsKey("results")
        ? decoded["results"]
        : decoded;
  }

  static Future<List<dynamic>> getCoWorkerRequests(String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/requests/coworker/"),
      headers: _headers(token),
    );
    final decoded = jsonDecode(response.body);
    return decoded is Map && decoded.containsKey("results")
        ? decoded["results"]
        : decoded;
  }

  static Future<List<dynamic>> getTodaysRequests(String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/requests/today/"),
      headers: _headers(token),
    );
    final decoded = jsonDecode(response.body);
    return decoded is Map && decoded.containsKey("results")
        ? decoded["results"]
        : decoded;
  }

  static Future<bool> updateRequestStatus(
      String token, int requestId, String status) async {
    final response = await http.patch(
      Uri.parse("$baseUrl/requests/$requestId/"),
      headers: _headers(token),
      body: jsonEncode({"status": status}),
    );
    return response.statusCode == 200;
  }

  static Future<bool> assignCoWorker(
      String token, int requestId, int coworkerId) async {
    final response = await http.patch(
      Uri.parse("$baseUrl/requests/$requestId/"),
      headers: _headers(token),
      body: jsonEncode({"assigned_coworker": coworkerId}),
    );
    return response.statusCode == 200;
  }

  static Future<bool> completeRequest(String token, int requestId) async {
    final response = await http.post(
      Uri.parse("$baseUrl/requests/$requestId/complete/"),
      headers: _headers(token),
    );
    return response.statusCode == 200;
  }

  static Future<List<dynamic>> getCoWorkers(String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/coworkers/"),
      headers: _headers(token),
    );
    return jsonDecode(response.body);
  }

  static Future<bool> addCoWorker(
      String token, Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse("$baseUrl/coworkers/"),
      headers: _headers(token),
      body: jsonEncode(data),
    );
    return response.statusCode == 201;
  }

  static Future<bool> removeCoWorker(String token, int coworkerId) async {
    final response = await http.delete(
      Uri.parse("$baseUrl/coworkers/$coworkerId/"),
      headers: _headers(token),
    );
    return response.statusCode == 204;
  }

  static Future<bool> makePayment(
      String token, Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse("$baseUrl/payments/"),
      headers: _headers(token),
      body: jsonEncode(data),
    );
    return response.statusCode == 201;
  }

  static Future<List<dynamic>> getPaymentHistory(String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/payments/"),
      headers: _headers(token),
    );
    return jsonDecode(response.body);
  }

  static Future<List<dynamic>> getCoWorkerPayments(String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/payments/coworker/"),
      headers: _headers(token),
    );
    return jsonDecode(response.body);
  }

  static Future<bool> payCoWorker(
      String token, int coworkerId, double amount) async {
    final response = await http.post(
      Uri.parse("$baseUrl/payments/coworker/"),
      headers: _headers(token),
      body: jsonEncode({
        "coworker": coworkerId,
        "amount": amount,
      }),
    );
    return response.statusCode == 201;
  }

  static Future<bool> submitRating(
      String token, Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse("$baseUrl/ratings/"),
      headers: _headers(token),
      body: jsonEncode(data),
    );
    return response.statusCode == 201;
  }

  static Future<List<dynamic>> getWorkerRatings(String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/ratings/worker/"),
      headers: _headers(token),
    );
    return jsonDecode(response.body);
  }

  static Future<List<dynamic>> getAllRatings(String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/ratings/"),
      headers: _headers(token),
    );
    return jsonDecode(response.body);
  }

  static Future<bool> submitFeedback(
      String token, Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse("$baseUrl/feedback/"),
      headers: _headers(token),
      body: jsonEncode(data),
    );
    return response.statusCode == 201;
  }

  static Future<List<dynamic>> getAllFeedback(String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/feedback/"),
      headers: _headers(token),
    );
    return jsonDecode(response.body);
  }

  static Future<List<dynamic>> getAllUsers(String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/users/"),
      headers: _headers(token),
    );
    return jsonDecode(response.body);
  }

  static Future<int> getCreditPoints(String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/credit-points/"),
      headers: _headers(token),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body)['credit_points'];
    }
    return 0;
  }

  static Future<bool> addCreditPoints(String token, int points) async {
    final response = await http.post(
      Uri.parse("$baseUrl/credit-points/add/"),
      headers: _headers(token),
      body: jsonEncode({"points": points}),
    );
    return response.statusCode == 200;
  }
}
