import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:typed_data';
import 'dart:math';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class AddProductScreen extends StatefulWidget {
  final Map<String, dynamic>? productToEdit;
  
  const AddProductScreen({super.key, this.productToEdit});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _VariantOption {
  TextEditingController nameCtrl = TextEditingController();
  TextEditingController priceCtrl = TextEditingController(text: '0');
  
  _VariantOption({String? name, double? price}) {
    if (name != null) nameCtrl.text = name;
    if (price != null) priceCtrl.text = price.toString();
  }
}

class _VariantGroup {
  TextEditingController nameCtrl = TextEditingController();
  List<_VariantOption> options = [];

  _VariantGroup({String? name, List<dynamic>? existingOptions}) {
    if (name != null) nameCtrl.text = name;
    if (existingOptions != null && existingOptions.isNotEmpty) {
      options = existingOptions.map((o) => _VariantOption(
        name: o['option'], 
        price: double.tryParse(o['price_change'].toString()) ?? 0
      )).toList();
    } else {
      options.add(_VariantOption());
    }
  }
}

class _ImageSelection {
  final String? url;
  final Uint8List? bytes;
  final String? fileName;

  _ImageSelection({this.url, this.bytes, this.fileName});
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  bool _isAvailable = true;
  
  String? _selectedCategoryId;
  List<Map<String, dynamic>> _categories = [];
  bool _isLoading = false;

  List<_VariantGroup> _variantGroups = [];
  List<_ImageSelection> _images = [];
  List<String> _urlsToRemove = [];
  
  late stt.SpeechToText _speech;
  bool _isListeningName = false;
  bool _isListeningDesc = false;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _fetchCategories();
    if (widget.productToEdit != null) {
      final p = widget.productToEdit!;
      _nameController.text = p['name'] ?? '';
      _descriptionController.text = p['description'] ?? '';
      _priceController.text = p['price'].toString();
      _selectedCategoryId = p['category_id']?.toString();
      _isAvailable = p['is_available'] ?? true;
      
      final urls = p['image_urls'] as List<dynamic>? ?? [];
      _images = urls.map((u) => _ImageSelection(url: u.toString())).toList();
      
      _fetchVariants(p['id']);
    }
  }

  void _listen(TextEditingController controller, bool isNameField) async {
    bool isListening = isNameField ? _isListeningName : _isListeningDesc;
    if (!isListening) {
      bool available = await _speech.initialize(
        onStatus: (val) => print('onStatus: $val'),
        onError: (val) => print('onError: $val'),
      );
      if (available) {
        setState(() => isNameField ? _isListeningName = true : _isListeningDesc = true);
        _speech.listen(
          onResult: (val) => setState(() {
            controller.text = val.recognizedWords;
          }),
          localeId: 'ar_EG',
        );
      }
    } else {
      setState(() => isNameField ? _isListeningName = false : _isListeningDesc = false);
      _speech.stop();
    }
  }

  Future<void> _fetchVariants(String productId) async {
    final v = await Supabase.instance.client.from('product_variants').select().eq('product_id', productId);
    if (mounted) {
      setState(() {
        _variantGroups = List<Map<String, dynamic>>.from(v).map((vg) => _VariantGroup(
          name: vg['name'], 
          existingOptions: vg['options']
        )).toList();
      });
    }
  }

  Future<void> _fetchCategories() async {
    try {
      final res = await Supabase.instance.client.from('categories').select();
      if (mounted) {
        setState(() {
          _categories = List<Map<String, dynamic>>.from(res);
        });
      }
    } catch (e) {
      // Ignore
    }
  }

  Future<void> _pickImages() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: true,
      withData: true,
    );
    if (result != null) {
      setState(() {
        for (var file in result.files) {
          if (file.bytes != null) {
            _images.add(_ImageSelection(bytes: file.bytes, fileName: file.name));
          }
        }
      });
    }
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);

    try {
      final isEdit = widget.productToEdit != null;
      
      final productData = {
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'price': double.parse(_priceController.text.trim()),
        'category_id': _selectedCategoryId,
        'is_available': _isAvailable,
      };

      if (isEdit) {
        productData['id'] = widget.productToEdit!['id'];
      }

      final savedProduct = await Supabase.instance.client.from('products').upsert(productData).select().single();
      final productId = savedProduct['id'];

      // Handle Image Uploads
      List<String> finalImageUrls = [];
      for (var img in _images) {
        if (img.url != null) {
          finalImageUrls.add(img.url!);
        }
      }

      for (var url in _urlsToRemove) {
        try {
          final path = 'public/${url.split('/public/').last}';
          await Supabase.instance.client.storage.from('product-images').remove([path]);
        } catch(e) {}
      }

      for (var img in _images) {
        if (img.bytes != null && img.fileName != null) {
          final ext = img.fileName!.split('.').last;
          const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
          final random = Random();
          final randomStr = List.generate(10, (_) => chars[random.nextInt(chars.length)]).join();
          final fileName = '${DateTime.now().millisecondsSinceEpoch}-$randomStr.$ext';
          final path = 'public/$productId/$fileName';
          await Supabase.instance.client.storage.from('product-images').uploadBinary(path, img.bytes!);
          final publicUrl = Supabase.instance.client.storage.from('product-images').getPublicUrl(path);
          finalImageUrls.add(publicUrl);
        }
      }

      await Supabase.instance.client.from('products').update({'image_urls': finalImageUrls}).eq('id', productId);

      // Handle Variants
      await Supabase.instance.client.from('product_variants').delete().eq('product_id', productId);
      
      List<Map<String, dynamic>> newVariants = [];
      for (var group in _variantGroups) {
        final gName = group.nameCtrl.text.trim();
        if (gName.isEmpty) continue;

        List<Map<String, dynamic>> options = [];
        for (var opt in group.options) {
          final oName = opt.nameCtrl.text.trim();
          final oPrice = double.tryParse(opt.priceCtrl.text.trim()) ?? 0;
          if (oName.isNotEmpty) {
            options.add({'option': oName, 'price_change': oPrice});
          }
        }
        
        if (options.isNotEmpty) {
          newVariants.add({
            'product_id': productId,
            'name': gName,
            'options': options,
          });
        }
      }

      if (newVariants.isNotEmpty) {
        await Supabase.instance.client.from('product_variants').insert(newVariants);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ المنتج بنجاح')));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.productToEdit == null ? 'إضافة منتج جديد' : 'تعديل المنتج')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'اسم المنتج', border: OutlineInputBorder()),
                    validator: (val) => val == null || val.trim().isEmpty ? 'مطلوب' : null,
                  ),
                ),
                IconButton(
                  icon: Icon(_isListeningName ? Icons.mic : Icons.mic_none, color: _isListeningName ? Colors.red : null),
                  onPressed: () => _listen(_nameController, true),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _priceController,
              decoration: const InputDecoration(labelText: 'السعر', border: OutlineInputBorder(), suffixText: 'ج.م'),
              keyboardType: TextInputType.number,
              validator: (val) {
                if (val == null || val.trim().isEmpty) return 'مطلوب';
                if (double.tryParse(val.trim()) == null) return 'أدخل رقماً صحيحاً';
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _selectedCategoryId,
              decoration: const InputDecoration(labelText: 'التصنيف', border: OutlineInputBorder()),
              items: _categories.map((cat) => DropdownMenuItem<String>(value: cat['id'].toString(), child: Text(cat['name']))).toList(),
              onChanged: (val) => setState(() => _selectedCategoryId = val),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(labelText: 'الوصف (اختياري)', border: OutlineInputBorder()),
                    maxLines: 3,
                  ),
                ),
                IconButton(
                  icon: Icon(_isListeningDesc ? Icons.mic : Icons.mic_none, color: _isListeningDesc ? Colors.red : null),
                  onPressed: () => _listen(_descriptionController, false),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('متوفر للعرض'),
              value: _isAvailable,
              onChanged: (val) => setState(() => _isAvailable = val),
            ),
            const Divider(height: 32),
            const Text('الصور', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ..._images.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final img = entry.value;
                  return Stack(
                    children: [
                      Container(
                        width: 100, height: 100,
                        decoration: BoxDecoration(border: Border.all(color: Colors.grey)),
                        child: img.url != null 
                            ? Image.network(img.url!, fit: BoxFit.cover)
                            : Image.memory(img.bytes!, fit: BoxFit.cover),
                      ),
                      Positioned(
                        top: 0, right: 0,
                        child: IconButton(
                          icon: const Icon(Icons.cancel, color: Colors.red),
                          onPressed: () {
                            setState(() {
                              if (img.url != null) _urlsToRemove.add(img.url!);
                              _images.removeAt(idx);
                            });
                          },
                        ),
                      )
                    ],
                  );
                }),
                InkWell(
                  onTap: _pickImages,
                  child: Container(
                    width: 100, height: 100,
                    decoration: BoxDecoration(border: Border.all(color: Colors.grey)),
                    child: const Icon(Icons.add_a_photo, size: 40, color: Colors.grey),
                  ),
                )
              ],
            ),
            const Divider(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('الخيارات (مثل الحجم)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                TextButton(
                  onPressed: () => setState(() => _variantGroups.add(_VariantGroup())),
                  child: const Text('+ مجموعة جديدة'),
                )
              ],
            ),
            ..._variantGroups.map((vg) => Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: TextField(controller: vg.nameCtrl, decoration: const InputDecoration(labelText: 'اسم المجموعة', isDense: true))),
                        IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => setState(() => _variantGroups.remove(vg))),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...vg.options.map((opt) => Padding(
                      padding: const EdgeInsets.only(bottom: 8.0, right: 16.0),
                      child: Row(
                        children: [
                          Expanded(flex: 2, child: TextField(controller: opt.nameCtrl, decoration: const InputDecoration(labelText: 'اسم الخيار', isDense: true))),
                          const SizedBox(width: 8),
                          Expanded(flex: 1, child: TextField(controller: opt.priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'تغير السعر (+/-)', isDense: true))),
                          IconButton(icon: const Icon(Icons.close, color: Colors.red), onPressed: () => setState(() => vg.options.remove(opt))),
                        ],
                      ),
                    )),
                    TextButton(onPressed: () => setState(() => vg.options.add(_VariantOption())), child: const Text('+ إضافة خيار'))
                  ],
                ),
              ),
            )),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isLoading ? null : _saveProduct,
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50), backgroundColor: Colors.red, foregroundColor: Colors.white),
              child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('حفظ المنتج', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}
