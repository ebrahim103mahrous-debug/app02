import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:flutter/services.dart' show rootBundle;

class OrdersTab extends StatefulWidget {
  const OrdersTab({super.key});

  @override
  State<OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends State<OrdersTab> {
  String _selectedPeriod = 'all';
  DateTime? _customStartDate;
  DateTime? _customEndDate;

  static const Map<String, Map<String, dynamic>> statusMap = {
    'new': {'text': 'جديد', 'color': Colors.blue},
    'accepted': {'text': 'مقبول', 'color': Colors.cyan},
    'preparing': {'text': 'قيد التجهيز', 'color': Colors.orange},
    'ready': {'text': 'جاهز', 'color': Colors.cyan},
    'out_for_delivery': {'text': 'في الطريق', 'color': Colors.cyan},
    'completed': {'text': 'مكتمل', 'color': Colors.green},
    'rejected': {'text': 'مرفوض', 'color': Colors.grey},
  };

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

  void _onPeriodChanged(String period) async {
    if (period == 'custom') {
      final range = await showDateRangePicker(
        context: context,
        firstDate: DateTime(2020),
        lastDate: DateTime.now(),
      );
      if (range != null) {
        setState(() {
          _selectedPeriod = 'custom';
          _customStartDate = range.start;
          _customEndDate = DateTime(range.end.year, range.end.month, range.end.day, 23, 59, 59);
        });
      }
    } else {
      setState(() {
        _selectedPeriod = period;
      });
    }
  }

  Future<void> _updateOrderStatus(String orderId, String newStatus) async {
    try {
      await Supabase.instance.client.from('orders').update({'status': newStatus}).eq('id', orderId);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تحديث حالة الطلب')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
    }
  }

  Future<void> _printInvoice(Map<String, dynamic> order, List<dynamic> items) async {
    final fontData = await rootBundle.load('fonts/Cairo-Regular.ttf').catchError((_) => rootBundle.load('packages/pdf/open-sans.ttf'));
    final ttf = pw.Font.ttf(fontData);

    final settingsRes = await Supabase.instance.client.from('store_settings').select().maybeSingle();
    final storeName = settingsRes?['store_name'] ?? 'متجري';
    final storeAddress = settingsRes?['address'] ?? '';
    final storePhones = (settingsRes?['phone_numbers'] as List<dynamic>?)?.join(' - ') ?? '';
    final footerMsg = settingsRes?['invoice_footer_message'] ?? 'شكرًا لتعاملكم معنا!';

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(base: ttf),
        textDirection: pw.TextDirection.rtl,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(storeName, style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                    pw.Text(storeAddress),
                    pw.Text(storePhones),
                    pw.SizedBox(height: 10),
                    pw.Divider(),
                  ]
                )
              ),
              pw.SizedBox(height: 20),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('إلى العميل:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      pw.Text(order['customer_name'] ?? ''),
                      pw.Text(order['customer_phone'] ?? ''),
                      pw.Text(order['customer_address'] ?? 'لا يوجد عنوان'),
                    ]
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('رقم الفاتورة: #${order['id']}'),
                      pw.Text('تاريخ الطلب: ${DateFormat('yyyy-MM-dd HH:mm').format(DateTime.parse(order['created_at'] ?? DateTime.now().toIso8601String()))}'),
                      pw.Text('طريقة الدفع: ${order['payment_method'] ?? ''}'),
                    ]
                  )
                ]
              ),
              pw.SizedBox(height: 20),
              pw.TableHelper.fromTextArray(
                context: context,
                headers: ['#', 'الصنف', 'الكمية', 'السعر', 'الإجمالي'],
                data: items.asMap().entries.map((entry) {
                  int idx = entry.key;
                  var item = entry.value;
                  final productName = item['products']?['name'] ?? 'منتج محذوف';
                  final qty = item['quantity'];
                  final price = double.parse(item['unit_price'].toString());
                  
                  String optionsTxt = '';
                  if (item['selected_options'] != null) {
                    final opts = item['selected_options'] as Map<String, dynamic>;
                    opts.forEach((k, v) {
                      optionsTxt += '$k: ${v is Map ? v['option'] : v}\n';
                    });
                  }

                  return [
                    '${idx + 1}',
                    '$productName\n$optionsTxt',
                    '$qty',
                    '${price.toStringAsFixed(2)}',
                    '${(price * qty).toStringAsFixed(2)}'
                  ];
                }).toList(),
              ),
              pw.SizedBox(height: 20),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Text('الإجمالي النهائي: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.Text('${double.parse(order['total_amount'].toString()).toStringAsFixed(2)} ج.م', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                ]
              ),
              if (order['notes'] != null && order['notes'].toString().trim().isNotEmpty) ...[
                pw.SizedBox(height: 20),
                pw.Text('ملاحظات العميل:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.Text(order['notes']),
              ],
              pw.Spacer(),
              pw.Divider(),
              pw.Center(child: pw.Text(footerMsg)),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  void _showOrderDetails(Map<String, dynamic> order) async {
    showDialog(context: context, builder: (_) => const Center(child: CircularProgressIndicator()));
    
    final itemsRes = await Supabase.instance.client
        .from('order_items')
        .select('*, products(name, image_urls)')
        .eq('order_id', order['id']);
        
    if (mounted) Navigator.pop(context); // close loading

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(16),
          height: MediaQuery.of(ctx).size.height * 0.8,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('تفاصيل الطلب #${order['id']}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                ],
              ),
              const Divider(),
              Expanded(
                child: ListView(
                  children: [
                    const Text('معلومات العميل', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('الاسم: ${order['customer_name'] ?? ''}'),
                    Text('الهاتف: ${order['customer_phone'] ?? ''}'),
                    Text('العنوان: ${order['customer_address'] ?? 'غير محدد'}'),
                    const Divider(),
                    const Text('ملاحظات العميل', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(order['notes']?.toString().isNotEmpty == true ? order['notes'] : 'لا يوجد'),
                    const Divider(),
                    const Text('الأصناف', style: TextStyle(fontWeight: FontWeight.bold)),
                    ...itemsRes.map((item) {
                      final productName = item['products']?['name'] ?? 'منتج محذوف';
                      return ListTile(
                        title: Text('${item['quantity']}x $productName'),
                        subtitle: item['selected_options'] != null 
                            ? Text((item['selected_options'] as Map).entries.map((e) => '${e.key}: ${e.value is Map ? e.value['option'] : e.value}').join(', '))
                            : null,
                        trailing: Text('${(item['unit_price'] * item['quantity']).toStringAsFixed(2)} ج.م'),
                      );
                    }),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('الإجمالي', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Text('${double.parse(order['total_amount'].toString()).toStringAsFixed(2)} ج.م', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    )
                  ],
                ),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                onPressed: () {
                  Navigator.pop(ctx);
                  _printInvoice(order, itemsRes);
                },
                icon: const Icon(Icons.print),
                label: const Text('طباعة الفاتورة'),
              )
            ],
          ),
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    final range = _getDateRange();
    
    Stream<List<Map<String, dynamic>>> ordersStream;
    var query = Supabase.instance.client.from('orders').stream(primaryKey: ['id']).order('created_at', ascending: false);
    
    // Note: Supabase streams do not support complex gte/lte filters natively in flutter without functions or edge cases,
    // so we fetch stream then filter locally if needed, or just use FutureBuilder.
    // For admin.html it was Future, but let's just do stream and local filter for real-time.
    ordersStream = query;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('فلترة الطلبات', style: TextStyle(fontWeight: FontWeight.bold)),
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
                    Text('الفترة: ${DateFormat('yyyy-MM-dd').format(_customStartDate!)} إلى ${DateFormat('yyyy-MM-dd').format(_customEndDate!)}', style: const TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<List<Map<String, dynamic>>>(
            stream: ordersStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('خطأ: ${snapshot.error}'));
              }
              
              var orders = snapshot.data ?? [];
              
              if (range != null) {
                orders = orders.where((o) {
                  final created = DateTime.parse(o['created_at']);
                  return created.isAfter(range.start) && created.isBefore(range.end);
                }).toList();
              }

              if (orders.isEmpty) {
                return const Center(child: Text('لا توجد طلبات تطابق الفلتر الحالي.'));
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  final order = orders[index];
                  final statusInfo = statusMap[order['status']] ?? {'text': order['status'], 'color': Colors.grey};
                  
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(color: statusInfo['color'], width: 2),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('طلب #${order['id']} - ${order['customer_name']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(color: statusInfo['color'], borderRadius: BorderRadius.circular(12)),
                                child: Text(statusInfo['text'], style: const TextStyle(color: Colors.white, fontSize: 12)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(DateFormat('yyyy-MM-dd HH:mm').format(DateTime.parse(order['created_at'])), style: const TextStyle(color: Colors.grey)),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('${order['total_amount']} ج.م', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              Text(order['payment_method'] ?? ''),
                            ],
                          ),
                          const Divider(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              DropdownButton<String>(
                                value: statusMap.containsKey(order['status']) ? order['status'] : null,
                                items: statusMap.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value['text']))).toList(),
                                onChanged: (val) {
                                  if (val != null) _updateOrderStatus(order['id'].toString(), val);
                                },
                              ),
                              ElevatedButton(
                                onPressed: () => _showOrderDetails(order),
                                child: const Text('التفاصيل'),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
