import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../data/local/database_helper.dart';

class AdminCustomizationTab extends StatefulWidget {
  const AdminCustomizationTab({Key? key}) : super(key: key);

  @override
  State<AdminCustomizationTab> createState() => _AdminCustomizationTabState();
}

class _AdminCustomizationTabState extends State<AdminCustomizationTab> {
  final TextEditingController _greetingCtrl = TextEditingController();
  List<Map<String, dynamic>> _banners = [];
  bool isLoading = true;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final greeting = await DatabaseHelper.instance.getSetting('greeting', 'ماذا تشتهي اليوم؟');
    final bannersJson = await DatabaseHelper.instance.getSetting('banners', '[]');
    
    if (mounted) {
      setState(() {
        _greetingCtrl.text = greeting;
        try {
          _banners = List<Map<String, dynamic>>.from(jsonDecode(bannersJson));
        } catch (_) {
          _banners = [];
        }
        isLoading = false;
      });
    }
  }

  Future<void> _saveSettings() async {
    await DatabaseHelper.instance.saveSetting('greeting', _greetingCtrl.text);
    await DatabaseHelper.instance.saveSetting('banners', jsonEncode(_banners));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم نشر التحديثات للجمهور بنجاح!'), backgroundColor: AppTheme.accentColor),
      );
    }
  }

  Future<void> _pickImageAndAddBanner() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        final bytes = await image.readAsBytes();
        final base64String = 'data:image/png;base64,${base64Encode(bytes)}';
        setState(() {
          _banners.add({
            'id': DateTime.now().millisecondsSinceEpoch.toString(),
            'imageUrl': base64String,
            'title': 'عرض جديد!',
            'isActive': true,
          });
        });
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  void _editBannerTitle(int index) {
    final ctrl = TextEditingController(text: _banners[index]['title']);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تعديل النص'),
        content: TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'نص البانر')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              setState(() => _banners[index]['title'] = ctrl.text);
              Navigator.pop(context);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    if (isLoading) return const Center(child: CircularProgressIndicator());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('تخصيص واجهة التطبيق', style: Theme.of(context).textTheme.titleLarge),
            ElevatedButton.icon(
              onPressed: _saveSettings,
              icon: const Icon(Icons.save, color: Colors.white),
              label: const Text('نشر التحديثات للجمهور', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 5))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('النص الترحيبي (Greeting Text)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 16),
              TextField(
                controller: _greetingCtrl,
                decoration: const InputDecoration(
                  labelText: 'يظهر أعلى الشاشة الرئيسية',
                  border: OutlineInputBorder(),
                  hintText: 'مثال: ماذا تشتهي اليوم؟',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 5))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('الشرائح المميزة الإعلانية (Hero Slider/Banners)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    TextButton.icon(
                      onPressed: _pickImageAndAddBanner,
                      icon: const Icon(Icons.add_photo_alternate),
                      label: const Text('إضافة بانر جديد'),
                    )
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: isMobile ? 1 : 3,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: isMobile ? 2.5 : 2,
                    ),
                    itemCount: _banners.length,
                    itemBuilder: (context, index) {
                      final banner = _banners[index];
                      return Stack(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              image: DecorationImage(
                                image: banner['imageUrl'].startsWith('data:image') 
                                  ? MemoryImage(base64Decode(banner['imageUrl'].split(',').last)) as ImageProvider
                                  : NetworkImage(banner['imageUrl']),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              color: banner['isActive'] ? Colors.black.withOpacity(0.3) : Colors.black.withOpacity(0.7),
                            ),
                          ),
                          if (!banner['isActive'])
                            const Center(child: Text('غير نشط', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold))),
                          Positioned(
                            bottom: 16,
                            left: 16,
                            right: 16,
                            child: Text(
                              banner['title'],
                              style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: Colors.white,
                                  child: IconButton(
                                    icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
                                    onPressed: () => _editBannerTitle(index),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                CircleAvatar(
                                  backgroundColor: Colors.white,
                                  child: IconButton(
                                    icon: Icon(banner['isActive'] ? Icons.visibility : Icons.visibility_off, color: Colors.grey, size: 20),
                                    onPressed: () => setState(() => banner['isActive'] = !banner['isActive']),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                CircleAvatar(
                                  backgroundColor: Colors.white,
                                  child: IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                                    onPressed: () => setState(() => _banners.removeAt(index)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
