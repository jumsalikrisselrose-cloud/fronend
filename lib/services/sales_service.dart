
import 'api_service.dart';

class SalesService {
  // GET ALL SALES
  static Future<List<dynamic>> getSales() async {
    final response = await ApiService.get('/sales');

    return List<dynamic>.from(response);
  }

  // RECORD A SALE
  static Future<Map<String, dynamic>> addSale({
    required int productId,
    required int quantity,
  }) async {
    final response = await ApiService.post(
      '/sales',
      body: {
        'product_id': productId,
        'quantity': quantity,
      },
    );

    return Map<String, dynamic>.from(response);
  }

  // UPDATE SALE
  static Future<Map<String, dynamic>> updateSale({
    required int saleId,
    required int quantity,
  }) async {
    final response = await ApiService.put(
      '/sales/$saleId',
      body: {
        'quantity': quantity,
      },
    );

    return Map<String, dynamic>.from(response);
  }

  // DELETE SALE
  static Future<void> deleteSale(int saleId) async {
    await ApiService.delete('/sales/$saleId');
  }
}
