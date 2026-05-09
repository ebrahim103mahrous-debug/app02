import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shop_app_flutter/screens/products/add_product_screen.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shop_app_flutter/core/download_helper.dart';

class ProductsTab extends StatefulWidget {
  const ProductsTab({super.key});

  @override
  State<ProductsTab> createState() => _ProductsTabState();
}

class _ProductsTabState extends State<ProductsTab> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  List<Map<String, dynamic>> _categories = [];
  Map<String, List<Map<String, dynamic>>> _productsByCategory = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    try {
      final catRes = await Supabase.instance.client.from('categories').select().order('name');
      final prodRes = await Supabase.instance.client.from('products').select('*, categories(name)').order('name');

      final List<Map<String, dynamic>> products = List<Map<String, dynamic>>.from(prodRes);
      
      final Map<String, List<Map<String, dynamic>>> grouped = {};
      for (var p in products) {
        final catName = p['categories']?['name'] ?? 'بدون تصنيف';
        grouped.putIfAbsent(catName, () => []).add(p);
      }

      if (mounted) {
        setState(() {
          _categories = List<Map<String, dynamic>>.from(catRes);
          _productsByCategory = grouped;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteProduct(String id) async {
    bool confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد من حذف هذا المنتج؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حذف', style: TextStyle(color: Colors.red))),
        ],
      ),
    ) ?? false;

    if (!confirm) return;

    try {
      await Supabase.instance.client.from('products').delete().eq('id', id);
      _fetchData();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حذف المنتج')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
    }
  }

  Future<void> _deleteCategory(String id) async {
    bool confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد من الحذف؟ سيتم فك ارتباط المنتجات بهذا التصنيف.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حذف', style: TextStyle(color: Colors.red))),
        ],
      ),
    ) ?? false;

    if (!confirm) return;

    try {
      await Supabase.instance.client.from('categories').delete().eq('id', id);
      _fetchData();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حذف التصنيف')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
    }
  }

  void _showCategoryModal([Map<String, dynamic>? category]) {
    final nameCtrl = TextEditingController(text: category?['name'] ?? '');
    final descCtrl = TextEditingController(text: category?['description'] ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 16, right: 16, top: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(category == null ? 'إضافة تصنيف' : 'تعديل التصنيف', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم التصنيف')),
              const SizedBox(height: 8),
              TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'الوصف (اختياري)')),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  if (nameCtrl.text.isEmpty) return;
                  final data = {'name': nameCtrl.text, 'description': descCtrl.text};
                  if (category != null) data['id'] = category['id'];

                  await Supabase.instance.client.from('categories').upsert(data);
                  Navigator.pop(ctx);
                  _fetchData();
                },
                child: const Text('حفظ'),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Future<void> _backupData() async {
    setState(() => _isLoading = true);
    try {
      final categories = await Supabase.instance.client.from('categories').select('*');
      final products = await Supabase.instance.client.from('products').select('*, category:categories(name), variants:product_variants(*)');
      
      final backupData = {
        'categories': categories,
        'products': products,
      };
      
      final jsonStr = jsonEncode(backupData);
      
      if (kIsWeb) {
        downloadJsonWeb(jsonStr, 'backup-${DateTime.now().toIso8601String().substring(0, 10)}.json');
      } else {
        // Mobile/Desktop not implemented for simplicity
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('النسخ الاحتياطي مدعوم على المتصفح حالياً')));
      }
      
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إنشاء النسخة الاحتياطية بنجاح')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ في النسخ الاحتياطي: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _restoreData() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['json']);
    if (result == null || result.files.single.bytes == null) return;
    
    bool confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تأكيد الاستعادة'),
        content: const Text('هل أنت متأكد من استعادة البيانات؟ سيتم تحديث البيانات الحالية ومنع التكرار.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('استعادة', style: TextStyle(color: Colors.red))),
        ],
      ),
    ) ?? false;

    if (!confirm) return;

    setState(() => _isLoading = true);
    try {
      final jsonStr = utf8.decode(result.files.single.bytes!);
      final data = jsonDecode(jsonStr);
      
      if (data['categories'] == null || data['products'] == null) throw Exception('ملف غير صالح');
      
      // Upsert Categories
      for (var cat in data['categories']) {
        await Supabase.instance.client.from('categories').upsert({'name': cat['name'], 'description': cat['description']}, onConflict: 'name');
      }
      
      await _fetchData(); // Refresh categories
      
      // Upsert Products
      for (var prod in data['products']) {
        final categoryName = prod['category']?['name'];
        final category = _categories.firstWhere((c) => c['name'] == categoryName, orElse: () => <String, dynamic>{});
        
        final productData = {
          'name': prod['name'],
          'description': prod['description'],
          'price': prod['price'],
          'is_available': prod['is_available'],
          'image_urls': prod['image_urls'],
          'category_id': category['id'],
        };
        
        final savedProd = await Supabase.instance.client.from('products').upsert(productData, onConflict: 'name').select().single();
        
        // Variants
        await Supabase.instance.client.from('product_variants').delete().eq('product_id', savedProd['id']);
        
        if (prod['variants'] != null) {
          List<Map<String, dynamic>> newVariants = [];
          for (var v in prod['variants']) {
            newVariants.add({
              'product_id': savedProd['id'],
              'name': v['name'],
              'options': v['options'],
            });
          }
          if (newVariants.isNotEmpty) {
            await Supabase.instance.client.from('product_variants').insert(newVariants);
          }
        }
      }
      
      await _fetchData();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم استعادة البيانات بنجاح')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('فشل الاستعادة: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabBar(
          controller: _tabController,
          labelColor: Colors.black,
          tabs: const [
            Tab(text: 'المنتجات'),
            Tab(text: 'التصنيفات'),
          ],
        ),
        Expanded(
          child: _isLoading 
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                controller: _tabController,
                children: [
                  // Products Tab
                  Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 50)),
                          onPressed: () async {
                            await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddProductScreen()));
                            _fetchData();
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('إضافة منتج جديد'),
                        ),
                      ),
                      Expanded(
                        child: _productsByCategory.isEmpty
                            ? const Center(child: Text('لا توجد منتجات'))
                            : ListView.builder(
                                itemCount: _productsByCategory.length,
                                itemBuilder: (context, index) {
                                  final categoryName = _productsByCategory.keys.elementAt(index);
                                  final products = _productsByCategory[categoryName]!;
                                  return ExpansionTile(
                                    title: Text('$categoryName (${products.length})', style: const TextStyle(fontWeight: FontWeight.bold)),
                                    initiallyExpanded: index == 0,
                                    children: products.map((p) {
                                      final imgUrls = p['image_urls'] as List<dynamic>?;
                                      return ListTile(
                                        leading: imgUrls != null && imgUrls.isNotEmpty
                                            ? Image.network(imgUrls.first, width: 50, height: 50, fit: BoxFit.cover)
                                            : const Icon(Icons.image),
                                        title: Text(p['name']),
                                        subtitle: Text('${p['price']} ج.م \n${p['is_available'] ? "متوفر" : "غير متوفر"}'),
                                        isThreeLine: true,
                                        trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () async {
                                              await Navigator.push(context, MaterialPageRoute(builder: (_) => AddProductScreen(productToEdit: p)));
                                              _fetchData();
                                            }),
                                            IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteProduct(p['id'].toString())),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                  // Categories Tab
                  Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                          onPressed: () => _showCategoryModal(),
                          icon: const Icon(Icons.add),
                          label: const Text('إضافة تصنيف جديد'),
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          itemCount: _categories.length,
                          itemBuilder: (context, index) {
                            final cat = _categories[index];
                            return ListTile(
                              title: Text(cat['name']),
                              subtitle: Text(cat['description'] ?? ''),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showCategoryModal(cat)),
                                  IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteCategory(cat['id'].toString())),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      const Divider(),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text('إدارة البيانات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey, foregroundColor: Colors.white),
                              onPressed: _backupData,
                              icon: const Icon(Icons.download),
                              label: const Text('أخذ نسخة احتياطية (Backup)'),
                            ),
                            const SizedBox(height: 8),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
                              onPressed: _restoreData,
                              icon: const Icon(Icons.upload),
                              label: const Text('استعادة البيانات (Restore)'),
                            ),
                          ],
                        ),
                      )
                    ],
                  )
                ],
              ),
        ),
      ],
    );
  }
}
