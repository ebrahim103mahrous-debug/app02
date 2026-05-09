import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../data/local/database_helper.dart';

class AdminCategoriesTab extends StatefulWidget {
  const AdminCategoriesTab({Key? key}) : super(key: key);

  @override
  State<AdminCategoriesTab> createState() => _AdminCategoriesTabState();
}

class _AdminCategoriesTabState extends State<AdminCategoriesTab> {
  List<String> _categories = [];
  List<String> _tags = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final categories = await DatabaseHelper.instance.getCategories();
    final tags = await DatabaseHelper.instance.getTags();
    setState(() {
      _categories = categories;
      _tags = tags;
    });
  }

  void _addCategory() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إضافة تصنيف جديد'),
        content: TextField(controller: ctrl, decoration: const InputDecoration(hintText: 'مثال: عشاء')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () async {
              if (ctrl.text.isNotEmpty) {
                await DatabaseHelper.instance.addCategory(ctrl.text);
                _loadData();
                if (mounted) Navigator.pop(context);
              }
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }

  void _addTag() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إضافة فلتر ذكي (Tag)'),
        content: TextField(controller: ctrl, decoration: const InputDecoration(hintText: 'مثال: قليل الدسم')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () async {
              if (ctrl.text.isNotEmpty) {
                await DatabaseHelper.instance.addTag(ctrl.text);
                _loadData();
                if (mounted) Navigator.pop(context);
              }
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('التصنيفات والفلاتر', style: Theme.of(context).textTheme.titleLarge),
            ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم الحفظ بنجاح، التطبيق مُحدّث الآن'), backgroundColor: AppTheme.accentColor),
                );
              },
              icon: const Icon(Icons.save, color: Colors.white),
              label: const Text('حفظ التعديلات', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Expanded(
          child: Flex(
            direction: isMobile ? Axis.vertical : Axis.horizontal,
            children: [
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
                          const Expanded(child: Text('التصنيفات العلوية (Categories)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
                          IconButton(icon: const Icon(Icons.add_circle, color: AppTheme.primaryColor), onPressed: _addCategory),
                        ],
                      ),
                      const Divider(),
                      Expanded(
                        child: ReorderableListView(
                          onReorder: (oldIndex, newIndex) {},
                          children: _categories.map((cat) => _buildListItem(
                            cat, 
                            Icons.drag_indicator, 
                            ValueKey(cat),
                            () async {
                              await DatabaseHelper.instance.deleteCategory(cat);
                              _loadData();
                            }
                          )).toList(),
                        ),
                      )
                    ],
                  ),
                ),
              ),
              SizedBox(width: isMobile ? 0 : 24, height: isMobile ? 24 : 0),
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
                          const Expanded(child: Text('علامات الفلترة الذكية (Tags)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
                          IconButton(icon: const Icon(Icons.add_circle, color: AppTheme.primaryColor), onPressed: _addTag),
                        ],
                      ),
                      const Divider(),
                      Expanded(
                        child: ListView(
                          children: _tags.map((tag) => _buildListItem(
                            tag, 
                            Icons.label_outline, 
                            ValueKey('tag_$tag'),
                            () async {
                              await DatabaseHelper.instance.deleteTag(tag);
                              _loadData();
                            }
                          )).toList(),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildListItem(String title, IconData leadingIcon, Key key, VoidCallback onDelete) {
    return ListTile(
      key: key,
      leading: Icon(leadingIcon, color: Colors.grey),
      title: Text(title),
      trailing: IconButton(
        icon: const Icon(Icons.delete_outline, color: Colors.red),
        onPressed: onDelete,
      ),
    );
  }
}
