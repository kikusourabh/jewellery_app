// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants.dart';

class ApiService {
  static final _headers = {'Content-Type': 'application/json'};

  // ── GET ALL ────────────────────────────────────────────────────────────────
  static Future<List<Map<String, dynamic>>> getAll(String endpoint) async {
    final res = await http
        .get(Uri.parse('${AppConstants.baseUrl}/$endpoint'), headers: _headers)
        .timeout(const Duration(seconds: 10));
    final body = jsonDecode(res.body);
    if (res.statusCode == 200) {
      return List<Map<String, dynamic>>.from(body['data']);
    }
    throw Exception(body['message'] ?? 'Failed to load');
  }

  // ── CREATE ─────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> create(
      String endpoint, Map<String, dynamic> data) async {
    final res = await http
        .post(Uri.parse('${AppConstants.baseUrl}/$endpoint'),
            headers: _headers, body: jsonEncode(data))
        .timeout(const Duration(seconds: 10));
    final body = jsonDecode(res.body);
    if (res.statusCode == 201) return body['data'];
    throw Exception(body['message'] ?? 'Failed to create');
  }

  // ── UPDATE ─────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> update(
      String endpoint, int id, Map<String, dynamic> data) async {
    final res = await http
        .put(Uri.parse('${AppConstants.baseUrl}/$endpoint/$id'),
            headers: _headers, body: jsonEncode(data))
        .timeout(const Duration(seconds: 10));
    final body = jsonDecode(res.body);
    if (res.statusCode == 200) return body['data'];
    throw Exception(body['message'] ?? 'Failed to update');
  }

  // ── DELETE ─────────────────────────────────────────────────────────────────
  static Future<void> delete(String endpoint, int id) async {
    final res = await http
        .delete(Uri.parse('${AppConstants.baseUrl}/$endpoint/$id'),
            headers: _headers)
        .timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) {
      final body = jsonDecode(res.body);
      throw Exception(body['message'] ?? 'Failed to delete');
    }
  }
}
