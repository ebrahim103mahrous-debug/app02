import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class StatsTab extends StatefulWidget {
  const StatsTab({super.key});

  @override
  State<StatsTab> createState() => _StatsTabState();
}

class _StatsTabState extends State<StatsTab> {
  String _selectedPeriod = 'day';
  DateTime? _customStartDate;
  DateTime? _customEndDate;

  double _totalRevenue = 0.0;
  int _totalOrders = 0;
  double _averageOrderValue = 0.0;
  List<MapEntry<String, int>> _bestSellingProducts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchStats();
  }

  DateTimeRange? _getDateRange() {
    final now = DateTime.now();
    DateTime start;
    DateTime end = now;

    switch (_selectedPeriod) {
      case 'day':
        start = DateTime(now.year, now.month, now.day);
        end = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
        break;
      case 'week':
        start = now.subtract(Duration(days: now.weekday - 1));
        start = DateTime(start.year, start.month, start.day);
        break;
      case 'month':
        start = DateTime(now.year, now.month, 1);
        break;
      case 'custom':
        if (_customStartDate != null && _customEndDate != null) {
          start = _customStartDate!;
          end = _customEndDate!;
        } else {
          return null;
        }
        break;
      case 'all':
      default:
        return null;
    }
    return DateTimeRange(start: start, end: end);
  }

  Future<void> _fetchStats() async {
    setState(() => _isLoading = true);
    final range = _getDateRange();

    try {
      var query = Supabase.instance.client.from('orders').select('id, total_amount, status, created_at');
      if (range != null) {
        query = query.gte('created_at', range.start.toIso8601String());
        query = query.lte('created_at', range.end.toIso8601String());
      }

      final List<dynamic> data = await query;
      final completedOrders = data.where((o) => o['status'] == 'completed').toList();
      
      double revenue = 0.0;
      for (var order in completedOrders) {
        revenue += double.tryParse(order['total_amount'].toString()) ?? 0.0;
      }
      
      int ordersCount = data.length;
      double average = ordersCount > 0 ? revenue / ordersCount : 0.0;

      // Best selling
      var itemsQuery = Supabase.instance.client.from('order_items').select('quantity, products(name), created_at');
      if (range != null) {
        itemsQuery = itemsQuery.gte('created_at', range.start.toIso8601String());
        itemsQuery = itemsQuery.lte('created_at', range.end.toIso8601String());
      }

      final List<dynamic> itemsData = await itemsQuery;
      final Map<String, int> productSales = {};
      for (var item in itemsData) {
        final productName = item['products']?['name'] ?? 'منتج محذوف';
        final qty = int.tryParse(item['quantity'].toString()) ?? 1;
        productSales[productName] = (productSales[productName] ?? 0) + qty;
      }

      var sortedProducts = productSales.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      if (sortedProducts.length > 5) {
        sortedProducts = sortedProducts.take(5).toList();
      }

      if (mounted) {
        setState(() {
          _totalRevenue = revenue;
          _totalOrders = ordersCount;
          _averageOrderValue = average;
          _bestSellingProducts = sortedProducts;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
      }
    }
  }

  void _onPeriodChanged(String period) async {
    setState(() {
      _selectedPeriod = period;
    });
    if (period == 'custom') {
      final range = await showDateRangePicker(
        context: context,
        firstDate: DateTime(2020),
        lastDate: DateTime.now(),
      );
      if (range != null) {
        _customStartDate = range.start;
        _customEndDate = DateTime(range.end.year, range.end.month, range.end.day, 23, 59, 59);
        _fetchStats();
      } else {
        setState(() => _selectedPeriod = 'all');
        _fetchStats();
      }
    } else {
      _fetchStats();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('ملخص الأداء', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              DropdownButton<String>(
                value: _selectedPeriod,
                items: const [
                  DropdownMenuItem(value: 'day', child: Text('يومي')),
                  DropdownMenuItem(value: 'week', child: Text('أسبوعي')),
                  DropdownMenuItem(value: 'month', child: Text('شهري')),
                  DropdownMenuItem(value: 'all', child: Text('الكل')),
                  DropdownMenuItem(value: 'custom', child: Text('تحديد فترة')),
                ],
                onChanged: (val) {
                  if (val != null) _onPeriodChanged(val);
                },
              ),
            ],
          ),
          if (_selectedPeriod == 'custom' && _customStartDate != null && _customEndDate != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Text('الفترة: ${DateFormat('yyyy-MM-dd').format(_customStartDate!)} إلى ${DateFormat('yyyy-MM-dd').format(_customEndDate!)}', style: const TextStyle(color: Colors.grey)),
            ),
          const SizedBox(height: 16),
          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else ...[
            Row(
              children: [
                Expanded(child: _StatCard(title: 'إجمالي الإيرادات', value: '${_totalRevenue.toStringAsFixed(2)} ج.م', color: Colors.green)),
                const SizedBox(width: 16),
                Expanded(child: _StatCard(title: 'عدد الطلبات', value: '$_totalOrders', color: Colors.blue)),
              ],
            ),
            const SizedBox(height: 16),
            _StatCard(title: 'متوسط قيمة الطلب', value: '${_averageOrderValue.toStringAsFixed(2)} ج.م', color: Colors.orange),
            const SizedBox(height: 24),
            const Text('المنتجات الأكثر مبيعًا', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Card(
              child: _bestSellingProducts.isEmpty
                  ? const Padding(padding: EdgeInsets.all(16.0), child: Text('لا توجد مبيعات في الفترة المحددة.', style: TextStyle(color: Colors.grey)))
                  : ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _bestSellingProducts.length,
                      separatorBuilder: (context, index) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final product = _bestSellingProducts[index];
                        return ListTile(
                          title: Text(product.key),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(20)),
                            child: Text('${product.value}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        );
                      },
                    ),
            ),
          ]
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _StatCard({required this.title, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: color, width: 2, style: BorderStyle.solid),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(title, style: const TextStyle(color: Colors.grey, fontSize: 14)),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }
}
