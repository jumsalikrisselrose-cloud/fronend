
import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../services/dashboard_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<Map<String, dynamic>> dashboardFuture;

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  void loadDashboard() {
    dashboardFuture = DashboardService.getSummary();
  }

  String formatCurrency(dynamic value) {
    final amount = double.tryParse(value.toString()) ?? 0;
    return '₱${amount.toStringAsFixed(2)}';
  }

  Widget summaryCard({
    required String title,
    required dynamic amount,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const Spacer(),
              Icon(Icons.trending_up, color: color, size: 20),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.grey,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatCurrency(amount),
              style: const TextStyle(
                color: AppColors.dark,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget periodCard(String title, Map<String, dynamic> data) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.lightPink),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.burgundy,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          periodRow('Sales', data['total_sales']),
          periodRow('Expenses', data['total_expenses']),
          const Divider(height: 22),
          periodRow(
            'Estimated Income',
            data['estimated_income'],
            isBold: true,
          ),
        ],
      ),
    );
  }

  Widget periodRow(
    String title,
    dynamic amount, {
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.grey,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Text(
            formatCurrency(amount),
            style: TextStyle(
              fontSize: 13,
              color: isBold ? AppColors.burgundy : AppColors.dark,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.burgundy,
        elevation: 0,
        title: const Text(
          'SellTrack Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () {
              setState(loadDashboard);
            },
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: dashboardFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.burgundy,
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off,
                      size: 55,
                      color: AppColors.grey,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Unable to load dashboard',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.grey),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(loadDashboard);
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try Again'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.burgundy,
                        foregroundColor: AppColors.white,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final data = snapshot.data!;

          return RefreshIndicator(
            color: AppColors.burgundy,
            onRefresh: () async {
              setState(loadDashboard);
              await dashboardFuture;
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Business Overview',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.dark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Monitor your sales, expenses, and income.',
                    style: TextStyle(color: AppColors.grey),
                  ),
                  const SizedBox(height: 24),

                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns =
                          constraints.maxWidth >= 850 ? 3 : 1;

                      return GridView.count(
                        crossAxisCount: columns,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio:
                            columns == 3 ? 1.6 : 2.2,
                        children: [
                          summaryCard(
                            title: 'Total Sales',
                            amount: data['total_sales'],
                            icon: Icons.point_of_sale,
                            color: AppColors.burgundy,
                          ),
                          summaryCard(
                            title: 'Total Expenses',
                            amount: data['total_expenses'],
                            icon: Icons.money_off,
                            color: AppColors.red,
                          ),
                          summaryCard(
                            title: 'Estimated Income',
                            amount: data['estimated_income'],
                            icon: Icons.account_balance_wallet,
                            color: AppColors.green,
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 32),
                  const Text(
                    'Sales Summary',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.dark,
                    ),
                  ),
                  const SizedBox(height: 16),

                  periodCard(
                    'Daily Summary',
                    Map<String, dynamic>.from(data['daily']),
                  ),
                  const SizedBox(height: 14),
                  periodCard(
                    'Weekly Summary',
                    Map<String, dynamic>.from(data['weekly']),
                  ),
                  const SizedBox(height: 14),
                  periodCard(
                    'Monthly Summary',
                    Map<String, dynamic>.from(data['monthly']),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
