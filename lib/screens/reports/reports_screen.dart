
import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../services/dashboard_service.dart';
import '../../services/sales_service.dart';
import '../../services/expense_service.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  Map<String, dynamic> dashboard = {};
  List<dynamic> sales = [];
  List<dynamic> expenses = [];

  bool isLoading = true;

  String selectedPeriod = 'All Time';

  @override
  void initState() {
    super.initState();
    loadReports();
  }

  // LOAD REPORT DATA
  Future<void> loadReports() async {
    setState(() {
      isLoading = true;
    });

    try {
      final results = await Future.wait<dynamic>([
        DashboardService.getSummary(),
        SalesService.getSales(),
        ExpenseService.getExpenses(),
      ]);

      if (!mounted) return;

      setState(() {
        dashboard = Map<String, dynamic>.from(
          results[0] as Map,
        );

        sales = List<dynamic>.from(
          results[1] as List,
        );

        expenses = List<dynamic>.from(
          results[2] as List,
        );

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load reports: $e'),
          backgroundColor: AppColors.red,
        ),
      );
    }
  }

  // GET PERIOD DATA
  Map<String, dynamic> getPeriodData() {
    if (selectedPeriod == 'Daily') {
      return Map<String, dynamic>.from(
        dashboard['daily'] ?? {},
      );
    }

    if (selectedPeriod == 'Weekly') {
      return Map<String, dynamic>.from(
        dashboard['weekly'] ?? {},
      );
    }

    if (selectedPeriod == 'Monthly') {
      return Map<String, dynamic>.from(
        dashboard['monthly'] ?? {},
      );
    }

    return {
      'total_sales': sales.fold<double>(
        0,
        (sum, sale) =>
            sum +
            (double.tryParse(
                  sale['total_amount'].toString(),
                ) ??
                0),
      ),
      'total_expenses': expenses.fold<double>(
        0,
        (sum, expense) =>
            sum +
            (double.tryParse(
                  expense['amount'].toString(),
                ) ??
                0),
      ),
    };
  }

  // FORMAT CURRENCY
  String currency(dynamic value) {
    final amount = double.tryParse(value.toString()) ?? 0;
    return '₱${amount.toStringAsFixed(2)}';
  }

  // FORMAT DATE
  String formatDate(dynamic value) {
    if (value == null) return 'No date';

    try {
      final date = DateTime.parse(value.toString()).toLocal();

      return '${date.month.toString().padLeft(2, '0')}/'
          '${date.day.toString().padLeft(2, '0')}/'
          '${date.year}';
    } catch (_) {
      return value.toString();
    }
  }

  // REPORT SUMMARY CARD
  Widget buildReportCard({
    required String title,
    required String amount,
    required IconData icon,
    required Color iconColor,
  }) {
    return Card(
      elevation: 1,
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: AppColors.lightPink,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: 25,
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.grey,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    amount,
                    style: const TextStyle(
                      color: AppColors.dark,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // SALES RECORD
  Widget buildSalesRecord(Map<String, dynamic> sale) {
    final productName =
        sale['product_name']?.toString() ?? 'Deleted Product';

    final total = double.tryParse(
          sale['total_amount'].toString(),
        ) ??
        0;

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: AppColors.lightPink,
        child: const Icon(
          Icons.shopping_bag_outlined,
          color: AppColors.burgundy,
        ),
      ),
      title: Text(
        productName,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text(
        'Qty: ${sale['quantity']} • ${formatDate(sale['created_at'])}',
      ),
      trailing: Text(
        currency(total),
        style: const TextStyle(
          color: AppColors.green,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // EXPENSE RECORD
  Widget buildExpenseRecord(Map<String, dynamic> expense) {
    final amount = double.tryParse(
          expense['amount'].toString(),
        ) ??
        0;

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: AppColors.lightPink,
        child: const Icon(
          Icons.receipt_long_outlined,
          color: AppColors.burgundy,
        ),
      ),
      title: Text(
        expense['title']?.toString() ?? 'Untitled Expense',
        style: const TextStyle(
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text(
        formatDate(expense['created_at']),
      ),
      trailing: Text(
        currency(amount),
        style: const TextStyle(
          color: AppColors.red,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final periodData = getPeriodData();

    final salesAmount =
        double.tryParse(
          (periodData['total_sales'] ?? 0).toString(),
        ) ??
        0;

    final expensesAmount =
        double.tryParse(
          (periodData['total_expenses'] ?? 0).toString(),
        ) ??
        0;

    final income = salesAmount - expensesAmount;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.burgundy,
          onRefresh: loadReports,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HEADER
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Reports',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: AppColors.dark,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'View your sales and expense performance',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: isLoading ? null : loadReports,
                      icon: const Icon(Icons.refresh),
                      tooltip: 'Refresh Reports',
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // PERIOD FILTER
                const Text(
                  'Report Period',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.dark,
                  ),
                ),
                const SizedBox(height: 12),

                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    'All Time',
                    'Daily',
                    'Weekly',
                    'Monthly',
                  ].map((period) {
                    final isSelected = selectedPeriod == period;

                    return ChoiceChip(
                      label: Text(period),
                      selected: isSelected,
                      selectedColor: AppColors.lightPink,
                      checkmarkColor: AppColors.burgundy,
                      onSelected: (_) {
                        setState(() {
                          selectedPeriod = period;
                        });
                      },
                    );
                  }).toList(),
                ),

                const SizedBox(height: 24),

                if (isLoading)
                  const SizedBox(
                    height: 300,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.burgundy,
                      ),
                    ),
                  )
                else ...[
                  // FINANCIAL SUMMARY
                  const Text(
                    'Financial Summary',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.dark,
                    ),
                  ),
                  const SizedBox(height: 14),

                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cards = [
                        buildReportCard(
                          title: 'Total Sales',
                          amount: currency(salesAmount),
                          icon: Icons.trending_up,
                          iconColor: AppColors.green,
                        ),
                        buildReportCard(
                          title: 'Total Expenses',
                          amount: currency(expensesAmount),
                          icon: Icons.trending_down,
                          iconColor: AppColors.red,
                        ),
                        buildReportCard(
                          title: 'Estimated Income',
                          amount: currency(income),
                          icon: Icons.account_balance_wallet_outlined,
                          iconColor: AppColors.burgundy,
                        ),
                      ];

                      final columns = constraints.maxWidth >= 1000
                          ? 3
                          : constraints.maxWidth >= 600
                              ? 2
                              : 1;

                      if (columns == 1) {
                        return Column(
                          children: cards,
                        );
                      }

                      return GridView.count(
                        crossAxisCount: columns,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        childAspectRatio: 2.4,
                        children: cards,
                      );
                    },
                  ),

                  const SizedBox(height: 28),

                  // TRANSACTION OVERVIEW
                  const Text(
                    'Transaction Overview',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.dark,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Card(
                    color: AppColors.white,
                    elevation: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Text('Total Sales Transactions'),
                              const Spacer(),
                              Text(
                                sales.length.toString(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 25),
                          Row(
                            children: [
                              const Text('Total Expense Records'),
                              const Spacer(),
                              Text(
                                expenses.length.toString(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // SALES RECORDS
                  const Text(
                    'Sales Records',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.dark,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Card(
                    color: AppColors.white,
                    elevation: 1,
                    child: sales.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(24),
                            child: Center(
                              child: Text('No sales records available.'),
                            ),
                          )
                        : Column(
                            children: sales.take(5).map((sale) {
                              return buildSalesRecord(
                                Map<String, dynamic>.from(sale as Map),
                              );
                            }).toList(),
                          ),
                  ),

                  const SizedBox(height: 28),

                  // EXPENSE RECORDS
                  const Text(
                    'Expense Records',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.dark,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Card(
                    color: AppColors.white,
                    elevation: 1,
                    child: expenses.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(24),
                            child: Center(
                              child: Text('No expense records available.'),
                            ),
                          )
                        : Column(
                            children: expenses.take(5).map((expense) {
                              return buildExpenseRecord(
                                Map<String, dynamic>.from(
                                  expense as Map,
                                ),
                              );
                            }).toList(),
                          ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
