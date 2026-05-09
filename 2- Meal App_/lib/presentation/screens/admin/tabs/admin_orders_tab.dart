import 'dart:convert';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../data/local/database_helper.dart';

class AdminOrdersTab extends StatefulWidget {
  const AdminOrdersTab({Key? key}) : super(key: key);

  @override
  State<AdminOrdersTab> createState() => _AdminOrdersTabState();
}

class _AdminOrdersTabState extends State<AdminOrdersTab> {
  List<Map<String, dynamic>> _orders = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() => isLoading = true);
    final orders = await DatabaseHelper.instance.getOrders();
    setState(() {
      _orders = orders;
      isLoading = false;
    });
  }

  Future<void> _updateStatus(String id, String status) async {
    await DatabaseHelper.instance.updateOrderStatus(id, status);
    _loadOrders();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) return const Center(child: CircularProgressIndicator());
    if (_orders.isEmpty) {
      return const Center(child: Text('لا توجد طلبات حالياً.', style: TextStyle(fontSize: 18)));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('الطلبات الواردة', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 24),
        Expanded(
          child: ListView.builder(
            itemCount: _orders.length,
            itemBuilder: (context, index) {
              final order = _orders[index];
              final items = jsonDecode(order['items']) as List;
              final date = DateTime.parse(order['time']);
              
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('طلب #${order['id'].substring(order['id'].length - 5)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: order['status'] == 'مكتمل' ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              order['status'],
                              style: TextStyle(
                                color: order['status'] == 'مكتمل' ? Colors.green : Colors.orange,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      Row(
                        children: [
                          const Icon(Icons.person_outline, size: 20, color: Colors.grey),
                          const SizedBox(width: 8),
                          Text(order['customerName'], style: const TextStyle(fontSize: 16)),
                          const SizedBox(width: 24),
                          const Icon(Icons.phone_outlined, size: 20, color: Colors.grey),
                          const SizedBox(width: 8),
                          Text(order['phone'], style: const TextStyle(fontSize: 16)),
                          const SizedBox(width: 24),
                          const Icon(Icons.access_time, size: 20, color: Colors.grey),
                          const SizedBox(width: 8),
                          Text('${date.hour}:${date.minute.toString().padLeft(2, '0')}', style: const TextStyle(fontSize: 16)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text('تفاصيل الطلب:', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ...items.map((i) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: [
                            Text('${i['qty']}x ', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
                            Text(i['name']),
                            const Spacer(),
                            Text('\$${(i['price'] * i['qty']).toStringAsFixed(2)}'),
                          ],
                        ),
                      )).toList(),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('الإجمالي: \$${order['total'].toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                          Row(
                            children: [
                              if (order['status'] != 'مكتمل')
                                TextButton(
                                  onPressed: () => _updateStatus(order['id'], 'مكتمل'),
                                  child: const Text('تحديد كمكتمل', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                                ),
                              if (order['status'] != 'ملغي')
                                TextButton(
                                  onPressed: () => _updateStatus(order['id'], 'ملغي'),
                                  child: const Text('إلغاء الطلب', style: TextStyle(color: Colors.red)),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
