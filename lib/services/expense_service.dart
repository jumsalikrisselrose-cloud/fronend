
import 'api_service.dart';

class ExpenseService {
  // GET ALL EXPENSES
  static Future<List<dynamic>> getExpenses() async {
    final response = await ApiService.get('/expenses');

    return List<dynamic>.from(response);
  }

  // ADD EXPENSE
  static Future<Map<String, dynamic>> addExpense({
    required String title,
    required double amount,
  }) async {
    final response = await ApiService.post(
      '/expenses',
      body: {
        'title': title,
        'amount': amount,
      },
    );

    return Map<String, dynamic>.from(response);
  }

  // UPDATE EXPENSE
  static Future<Map<String, dynamic>> updateExpense({
    required int expenseId,
    required String title,
    required double amount,
  }) async {
    final response = await ApiService.put(
      '/expenses/$expenseId',
      body: {
        'title': title,
        'amount': amount,
      },
    );

    return Map<String, dynamic>.from(response);
  }

  // DELETE EXPENSE
  static Future<void> deleteExpense(int expenseId) async {
    await ApiService.delete('/expenses/$expenseId');
  }
}
