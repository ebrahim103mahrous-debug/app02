import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../data/local/database_helper.dart';

class AdminOverviewTab extends StatefulWidget {
  const AdminOverviewTab({Key? key}) : super(key: key);

  @override
  State<AdminOverviewTab> createState() => _AdminOverviewTabState();
}

class _AdminOverviewTabState extends State<AdminOverviewTab> {
  int totalMeals = 0;
  int activeCategories = 0;
  int totalTags = 0;
  int totalOrders = 0;
  List<Map<String, dynamic>> recentOrders = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final meals = await DatabaseHelper.instance.getAllMeals();
    final categories = await DatabaseHelper.instance.getCategories();
    final tags = await DatabaseHelper.instance.getTags();
    final orders = await DatabaseHelper.instance.getOrders();

    if (mounted) {
      setState(() {
        totalMeals = meals.length;
        activeCategories = categories.length;
        totalTags = tags.length;
        totalOrders = orders.length;
        recentOrders = orders.take(5).toList();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    if (isLoading) return const Center(child: CircularProgressIndicator());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isMobile)
          Column(
            children: [
              Row(
                children: [
                  Expanded(child: _buildKpiCard('إجمالي الوجبات', '$totalMeals', Icons.restaurant)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildKpiCard('التصنيفات النشطة', '$activeCategories', Icons.category)),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildKpiCard('إجمالي الفلاتر', '$totalTags', Icons.filter_list)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildKpiCard('إجمالي الطلبات', '$totalOrders', Icons.shopping_bag)),
                ],
              ),
            ],
          )
        else
          Row(
            children: [
              Expanded(child: _buildKpiCard('إجمالي الوجبات', '$totalMeals', Icons.restaurant)),
              const SizedBox(width: 16),
              Expanded(child: _buildKpiCard('التصنيفات النشطة', '$activeCategories', Icons.category)),
              const SizedBox(width: 16),
              Expanded(child: _buildKpiCard('إجمالي الفلاتر', '$totalTags', Icons.filter_list)),
              const SizedBox(width: 16),
              Expanded(child: _buildKpiCard('إجمالي الطلبات', '$totalOrders', Icons.shopping_bag)),
            ],
          ),
        const SizedBox(height: 32),
        Text('أحدث الطلبات', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 5))
              ],
            ),
            child: recentOrders.isEmpty
                ? const Center(child: Text('لا توجد طلبات بعد.'))
                : ListView.separated(
                    itemCount: recentOrders.length,
                    separatorBuilder: (context, index) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final order = recentOrders[index];
                      return ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: AppTheme.backgroundColor,
                          child: Icon(Icons.receipt_long, color: AppTheme.primaryColor),
                        ),
                        title: Text('طلب من ${order['customerName']}'),
                        subtitle: Text(order['status']),
                        trailing: Text('\$${order['total'].toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildKpiCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 5))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.primaryColor, size: 28),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textColor)),
        ],
      ),
    );
  }
}
