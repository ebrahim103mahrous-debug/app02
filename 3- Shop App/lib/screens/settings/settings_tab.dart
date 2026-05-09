import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SettingsTab extends StatefulWidget {
  const SettingsTab({super.key});

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phonesController = TextEditingController();
  final _workingHoursController = TextEditingController();
  final _invoiceFooterController = TextEditingController();
  
  bool _isLoading = true;

  List<Map<String, dynamic>> _paymentMethods = [];

  @override
  void initState() {
    super.initState();
    _fetchSettings();
    _fetchPaymentMethods();
  }

  Future<void> _fetchSettings() async {
    try {
      final data = await Supabase.instance.client.from('store_settings').select().maybeSingle();
      if (data != null) {
        _nameController.text = data['store_name'] ?? '';
        _addressController.text = data['address'] ?? '';
        final phones = data['phone_numbers'] as List<dynamic>?;
        if (phones != null) {
          _phonesController.text = phones.join(', ');
        }
        _workingHoursController.text = data['working_hours'] ?? '';
        _invoiceFooterController.text = data['invoice_footer_message'] ?? '';
      }
    } catch (e) {
      // Ignore
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchPaymentMethods() async {
    final res = await Supabase.instance.client.from('payment_methods').select().order('name');
    if (mounted) {
      setState(() {
        _paymentMethods = List<Map<String, dynamic>>.from(res);
      });
    }
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final phones = _phonesController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

    try {
      await Supabase.instance.client.from('store_settings').upsert({
        'id': 'a4e9a3a1-7023-4447-97d8-1e410a56f51c',
        'store_name': _nameController.text.trim(),
        'address': _addressController.text.trim(),
        'phone_numbers': phones,
        'working_hours': _workingHoursController.text.trim(),
        'invoice_footer_message': _invoiceFooterController.text.trim(),
      });
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ الإعدادات بنجاح')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteAllOrders() async {
    bool confirm1 = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تحذير'),
        content: const Text('هل أنت متأكد من حذف **جميع** الطلبات؟ هذا الإجراء لا يمكن التراجع عنه.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('تأكيد', style: TextStyle(color: Colors.red))),
        ],
      ),
    ) ?? false;

    if (!confirm1) return;

    bool confirm2 = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تأكيد نهائي'),
        content: const Text('سيتم حذف كل سجلات الطلبات بشكل دائم. هل تريد المتابعة؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('المتابعة وحذف الجميع', style: TextStyle(color: Colors.red))),
        ],
      ),
    ) ?? false;

    if (!confirm2) return;

    setState(() => _isLoading = true);
    try {
      await Supabase.instance.client.from('orders').delete().neq('status', 'this-is-a-dummy-value-to-delete-all');
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حذف جميع الطلبات بنجاح.')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showPaymentMethodModal([Map<String, dynamic>? pm]) {
    final nameCtrl = TextEditingController(text: pm?['name'] ?? '');
    final codeCtrl = TextEditingController(text: pm?['code'] ?? '');
    final detailsCtrl = TextEditingController(text: pm?['details'] ?? '');
    bool isEnabled = pm?['is_enabled'] ?? true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 16, right: 16, top: 16,),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(pm == null ? 'إضافة طريقة دفع' : 'تعديل طريقة الدفع', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'الاسم')),
                  const SizedBox(height: 8),
                  TextField(controller: codeCtrl, decoration: const InputDecoration(labelText: 'الكود (مثال: cod)')),
                  const SizedBox(height: 8),
                  TextField(controller: detailsCtrl, decoration: const InputDecoration(labelText: 'التفاصيل')),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    title: const Text('مفعل'),
                    value: isEnabled,
                    onChanged: (val) => setModalState(() => isEnabled = val),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () async {
                      if (nameCtrl.text.isEmpty || codeCtrl.text.isEmpty) return;
                      final data = {
                        'name': nameCtrl.text,
                        'code': codeCtrl.text,
                        'details': detailsCtrl.text,
                        'is_enabled': isEnabled,
                      };
                      if (pm != null) data['id'] = pm['id'];

                      await Supabase.instance.client.from('payment_methods').upsert(data);
                      Navigator.pop(ctx);
                      _fetchPaymentMethods();
                    },
                    child: const Text('حفظ'),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _deletePaymentMethod(String id) async {
    await Supabase.instance.client.from('payment_methods').delete().eq('id', id);
    _fetchPaymentMethods();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('إعدادات المتجر', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: 'اسم المتجر', border: OutlineInputBorder()),
                      validator: (val) => val == null || val.isEmpty ? 'مطلوب' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _addressController,
                      decoration: const InputDecoration(labelText: 'العنوان', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _phonesController,
                      decoration: const InputDecoration(labelText: 'أرقام الهواتف (افصل بينها بفاصلة)', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _workingHoursController,
                      decoration: const InputDecoration(labelText: 'مواعيد العمل', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _invoiceFooterController,
                      decoration: const InputDecoration(labelText: 'رسالة تذييل الفاتورة', border: OutlineInputBorder()),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 50)),
                      onPressed: _saveSettings,
                      icon: const Icon(Icons.check_circle),
                      label: const Text('حفظ إعدادات المتجر'),
                    )
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('إدارة طرق الدفع', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      IconButton(icon: const Icon(Icons.add_circle, color: Colors.blue), onPressed: () => _showPaymentMethodModal()),
                    ],
                  ),
                  const Divider(),
                  _paymentMethods.isEmpty
                      ? const Text('لا توجد طرق دفع مضافة.', style: TextStyle(color: Colors.grey))
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _paymentMethods.length,
                          itemBuilder: (ctx, idx) {
                            final pm = _paymentMethods[idx];
                            return ListTile(
                              title: Text('${pm['name']} (${pm['code']})'),
                              subtitle: Text('${pm['details'] ?? ''}\n${pm['is_enabled'] ? "مفعل" : "معطل"}'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showPaymentMethodModal(pm)),
                                  IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deletePaymentMethod(pm['id'])),
                                ],
                              ),
                            );
                          },
                        ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: Colors.red[50],
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text('منطقة الخطر', style: TextStyle(color: Colors.red, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('تحذير: الإجراء التالي لا يمكن التراجع عنه.', style: TextStyle(color: Colors.red)),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                    onPressed: _deleteAllOrders,
                    icon: const Icon(Icons.delete_forever),
                    label: const Text('مسح جميع الطلبات'),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
