
import 'api_service.dart';

class DashboardService {
  static Future<Map<String, dynamic>> getSummary() async {
    final response = await ApiService.get('/dashboard');

    return Map<String, dynamic>.from(response);
  }
}
