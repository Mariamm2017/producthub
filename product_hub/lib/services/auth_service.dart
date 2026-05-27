import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'api_service.dart';
import '../models/user.dart';

class AuthService {
  final ApiService _apiService = ApiService();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<User> login(String email, String password) async {
    final response = await _apiService.post('/auth/login', {
      'email': email,
      'password': password,
    });

    final token = response['data']['accessToken'];
    await _storage.write(key: 'access_token', value: token);
    
    return User.fromJson(response['data']['user']);
  }

  Future<void> register(String name, String email, String password, {String role = 'user'}) async {
    await _apiService.post('/auth/register', {
      'name': name,
      'email': email,
      'password': password,
      'role': role,
    });
  }

  Future<User?> getCurrentUser() async {
    try {
      final response = await _apiService.get('/auth/me');
      return User.fromJson(response['data']);
    } catch (e) {
      return null;
    }
  }

  Future<void> logout() async {
    try {
      await _apiService.post('/auth/logout', {});
    } catch (e) {
      // Ignore errors on logout
    } finally {
      await _storage.delete(key: 'access_token');
    }
  }

  Future<String?> getToken() async {
    return await _storage.read(key: 'access_token');
  }

  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null;
  }
}