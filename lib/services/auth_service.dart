
import 'api_service.dart';

class AuthService {
  // REGISTER
  static Future<Map<String, dynamic>> register({
    required String username,
    required String password,
  }) async {
    final response = await ApiService.post(
      '/auth/register',
      body: {
        'username': username,
        'password': password,
      },
    );

    return Map<String, dynamic>.from(response);
  }

  // LOGIN
  static Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    final response = await ApiService.post(
      '/auth/login',
      body: {
        'username': username,
        'password': password,
      },
    );

    return Map<String, dynamic>.from(response);
  }
}
