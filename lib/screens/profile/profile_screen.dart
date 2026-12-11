
import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _logout(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.burgundy,
                foregroundColor: AppColors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext);

                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const LoginScreen(),
                  ),
                  (route) => false,
                );
              },
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Profile',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.burgundy,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),

            CircleAvatar(
              radius: 55,
              backgroundColor: AppColors.lightPink,
              child: Icon(
                Icons.storefront,
                size: 55,
                color: AppColors.burgundy,
              ),
            ),

            const SizedBox(height: 16),

            const Text(
              'SellTrack',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: AppColors.burgundy,
              ),
            ),

            const SizedBox(height: 5),

            const Text(
              'Sales and Income Tracking System',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.grey,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 30),

            _buildSectionTitle('Application Information'),

            _buildInfoTile(
              icon: Icons.store,
              title: 'Application Name',
              subtitle: 'SellTrack',
            ),

            _buildInfoTile(
              icon: Icons.info_outline,
              title: 'Version',
              subtitle: '1.0.0',
            ),

            _buildInfoTile(
              icon: Icons.category_outlined,
              title: 'Application Type',
              subtitle: 'Sales and Inventory Management',
            ),

            const SizedBox(height: 20),

            _buildSectionTitle('Features'),

            _buildInfoTile(
              icon: Icons.inventory_2_outlined,
              title: 'Product Management',
              subtitle: 'Add, edit, view, and delete products.',
            ),

            _buildInfoTile(
              icon: Icons.point_of_sale_outlined,
              title: 'Sales Management',
              subtitle: 'Record and manage sales transactions.',
            ),

            _buildInfoTile(
              icon: Icons.money_off_outlined,
              title: 'Expense Management',
              subtitle: 'Track and manage business expenses.',
            ),

            _buildInfoTile(
              icon: Icons.bar_chart_outlined,
              title: 'Reports',
              subtitle: 'View sales, expenses, and income summaries.',
            ),

            _buildInfoTile(
              icon: Icons.dashboard_outlined,
              title: 'Dashboard',
              subtitle: 'View your business performance summary.',
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () => _logout(context),
                icon: const Icon(Icons.logout),
                label: const Text(
                  'Logout',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.burgundy,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'SellTrack v1.0.0',
              style: TextStyle(
                color: AppColors.grey,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: AppColors.burgundy,
          ),
        ),
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Card(
      color: AppColors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.lightPink,
          child: Icon(
            icon,
            color: AppColors.burgundy,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.grey,
          ),
        ),
      ),
    );
  }
}
