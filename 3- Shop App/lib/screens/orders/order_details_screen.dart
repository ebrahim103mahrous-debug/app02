import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OrderDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> order;

  const OrderDetailsScreen({super.key, required this.order});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  late String _currentStatus;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.order['status'] ?? 'new';
  }

  Future<void> _updateStatus(String newStatus) async {
    setState(() => _isLoading = true);
    try {
      await Supabase.instance.client
          .from('orders')
          .update({'status': newStatus})
          .eq('id', widget.order['id']);
      
      if (mounted) {
        setState(() {
          _currentStatus = newStatus;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم تحديث حالة الطلب بنجاح')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.order;
    return Scaffold(
      appBar: AppBar(
        title: Text('طلب #${o['id']}'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('معلومات العميل', style: Theme.of(context).textTheme.titleLarge),
                  const Divider(),
                  Text('الاسم: ${o['customer_name']}'),
                  Text('الهاتف: ${o['customer_phone']}'),
                  Text('العنوان: ${o['customer_address'] ?? 'غير محدد'}'),
                  Text('ملاحظات: ${o['notes'] ?? 'لا يوجد'}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('تفاصيل الدفع والحالة', style: Theme.of(context).textTheme.titleLarge),
                  const Divider(),
                  Text('الإجمالي: ${o['total_amount']} ج.م', style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('طريقة الدفع: ${o['payment_method']}'),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Text('تحديث الحالة: ', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(width: 8),
                      if (_isLoading)
                        const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      else
                        Expanded(
                          child: DropdownButton<String>(
                            value: _currentStatus,
                            isExpanded: true,
                            items: const [
                              DropdownMenuItem(value: 'new', child: Text('جديد')),
                              DropdownMenuItem(value: 'processing', child: Text('قيد التجهيز')),
                              DropdownMenuItem(value: 'completed', child: Text('مكتمل')),
                              DropdownMenuItem(value: 'cancelled', child: Text('ملغي')),
                            ],
                            onChanged: (val) {
                              if (val != null && val != _currentStatus) {
                                _updateStatus(val);
                              }
                            },
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text('عناصر الطلب', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          FutureBuilder<List<Map<String, dynamic>>>(
            future: _fetchOrderItems(o['id']),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: CircularProgressIndicator(),
                ));
              }
              if (snapshot.hasError) {
                return Text('خطأ: ${snapshot.error}');
              }
              
              final items = snapshot.data ?? [];
              if (items.isEmpty) {
                return const Text('لا توجد عناصر في هذا الطلب.');
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  final productName = item['products'] != null ? item['products']['name'] : 'منتج محذوف';
                  return Card(
                    child: ListTile(
                      title: Text(productName),
                      subtitle: Text('الكمية: ${item['quantity']} | السعر: ${item['unit_price']} ج.م'),
                      trailing: Text('${(item['quantity'] * item['unit_price']).toStringAsFixed(2)} ج.م', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Future<List<Map<String, dynamic>>> _fetchOrderItems(dynamic orderId) async {
    final res = await Supabase.instance.client
        .from('order_items')
        .select('*, products(name)')
        .eq('order_id', orderId);
    return List<Map<String, dynamic>>.from(res);
  }
}
