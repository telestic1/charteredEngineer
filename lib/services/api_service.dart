import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiService {
  // Default REST API Base URL (Supports localhost for Web/Desktop, 10.0.2.2 for Android Emulator, or Render URL)
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:5000/api';
    } else {
      // 10.0.2.2 is Android Emulator loopback alias for host machine localhost
      return 'http://10.0.2.2:5000/api';
    }
  }

  // Auth Headers helper
  static Map<String, String> _headers([String? token]) {
    final headers = {'Content-Type': 'application/json'};
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  // POST /auth/login
  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: _headers(),
        body: jsonEncode({'email': email, 'password': password}),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Cannot connect to backend server. Make sure node server.js is running! Error: $e'
      };
    }
  }

  // GET /leads
  static Future<Map<String, dynamic>> getLeads({
    String? category,
    String? status,
    String? assignedToId,
    String? token,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (category != null && category != 'All') queryParams['category'] = category;
      if (status != null && status != 'All') queryParams['status'] = status;
      if (assignedToId != null && assignedToId.isNotEmpty) queryParams['assignedToId'] = assignedToId;

      final uri = Uri.parse('$baseUrl/leads').replace(queryParameters: queryParams);
      final response = await http.get(uri, headers: _headers(token));

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Network Error: $e'};
    }
  }

  // POST /leads - Create Lead
  static Future<Map<String, dynamic>> createLead(Map<String, dynamic> leadData, String token) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/leads'),
        headers: _headers(token),
        body: jsonEncode(leadData),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Network Error: $e'};
    }
  }

  // PUT /leads/:id/status - Update Status & Add Notes
  static Future<Map<String, dynamic>> updateLeadStatus({
    required String leadId,
    required String status,
    required String note,
    required String author,
    required String token,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/leads/$leadId/status'),
        headers: _headers(token),
        body: jsonEncode({
          'status': status,
          'note': note,
          'author': author,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Network Error: $e'};
    }
  }

  // PUT /leads/:id/assign - Reassign Engineer
  static Future<Map<String, dynamic>> reassignLead({
    required String leadId,
    required String assignedToId,
    required String assignedToName,
    required String author,
    required String token,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/leads/$leadId/assign'),
        headers: _headers(token),
        body: jsonEncode({
          'assignedToId': assignedToId,
          'assignedToName': assignedToName,
          'author': author,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Network Error: $e'};
    }
  }

  // GET /team
  static Future<Map<String, dynamic>> getTeam(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/team'),
        headers: _headers(token),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Network Error: $e'};
    }
  }
}
