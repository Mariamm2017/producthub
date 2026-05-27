import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:5000/api';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _storage.read(key: 'access_token');
    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, dynamic>> get(String endpoint, {Map<String, String>? queryParams}) async {
    final uri = Uri.parse('$baseUrl$endpoint').replace(queryParameters: queryParams);
    final headers = await _getHeaders();
    
    final response = await http.get(uri, headers: headers);
    
    return _handleResponse(response);
  }
 Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> data) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    final headers = await _getHeaders();
    
    // Debug: Print what we're sending
    print('📡 POST $endpoint');
    print('📡 Data being sent: $data');
    
    final body = jsonEncode(data);
    print('📡 JSON body: $body');
    
    final response = await http.post(
      uri,
      headers: headers,
      body: body,
    );
    
    print('📡 Response status: ${response.statusCode}');
    print('📡 Response body: ${response.body}');
    
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> put(String endpoint, Map<String, dynamic> data) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    final headers = await _getHeaders();
    
    final response = await http.put(
      uri,
      headers: headers,
      body: jsonEncode(data),
    );
    
    return _handleResponse(response);
  }

  Future<void> delete(String endpoint) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    final headers = await _getHeaders();
    
    final response = await http.delete(uri, headers: headers);
    
    if (response.statusCode != 204 && response.statusCode != 200) {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Failed to delete');
    }
  }

Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return {};
      return jsonDecode(response.body);
    } else if (response.statusCode == 401) {
      throw Exception('Token expired, please login again');
    } else {
      try {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Something went wrong');
      } catch (e) {
        throw Exception('Server error: ${response.statusCode}');
      }
    }
  }

  Future<void> _clearTokenAndRedirect() async {
    await _storage.delete(key: 'access_token');
    // You can add navigation logic here
  }
}