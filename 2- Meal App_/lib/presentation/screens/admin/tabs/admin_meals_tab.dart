import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../data/local/database_helper.dart';
import '../../../../data/models/meal_model.dart';
import '../../../widgets/custom_image.dart';

class AdminMealsTab extends StatefulWidget {
  const AdminMealsTab({Key? key}) : super(key: key);

  @override
  State<AdminMealsTab> createState() => _AdminMealsTabState();
}

class _AdminMealsTabState extends State<AdminMealsTab> {
  List<MealModel> meals = [];

  @override
  void initState() {
    super.initState();
    _loadMeals();
  }

  Future<void> _loadMeals() async {
    final data = await DatabaseHelper.instance.getAllMeals();
    setState(() => meals = data);
  }

  void _showAddMealModal({MealModel? meal}) {
    showDialog(
      context: context,
      builder: (context) => _AddMealModal(meal: meal),
    ).then((_) => _loadMeals());
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('جميع الوجبات', style: Theme.of(context).textTheme.titleLarge),
            ElevatedButton.icon(
              onPressed: () => _showAddMealModal(),
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                'إضافة وجبة جديدة',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ListView.separated(
              itemCount: meals.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final meal = meals[index];
                return ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CustomImage(
                      imageUrl: meal.imageUrl,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    ),
                  ),
                  title: Text(
                    meal.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    meal.tags.isNotEmpty ? meal.tags.join(', ') : 'بدون تصنيف',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _showAddMealModal(meal: meal),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          await DatabaseHelper.instance.deleteMeal(meal.id);
                          _loadMeals();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('تم الحذف بنجاح'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _AddMealModal extends StatefulWidget {
  final MealModel? meal;
  const _AddMealModal({Key? key, this.meal}) : super(key: key);

  @override
  State<_AddMealModal> createState() => _AddMealModalState();
}

class _AddMealModalState extends State<_AddMealModal> {
  final _nameCtrl = TextEditingController();
  final _calCtrl = TextEditingController();
  final _timeCtrl = TextEditingController();
  final _imgCtrl = TextEditingController();

  bool isVegan = false;
  bool isHealthy = false;

  List<TextEditingController> ingredientsCtrls = [];
  List<TextEditingController> stepsCtrls = [];

  List<String> availableTags = [];
  List<String> availableCategories = [];

  List<String> selectedTags = [];

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadTagsAndCategories();

    if (widget.meal != null) {
      final m = widget.meal!;
      _nameCtrl.text = m.name;
      _calCtrl.text = m.calories.toString();
      _timeCtrl.text = m.prepTime.toString();
      _imgCtrl.text = m.imageUrl;
      isVegan = m.isVegan;
      isHealthy = m.isHealthy;

      selectedTags = List.from(m.tags);

      for (var ing in m.ingredients) {
        ingredientsCtrls.add(TextEditingController(text: ing));
      }
      for (var step in m.instructions) {
        stepsCtrls.add(TextEditingController(text: step));
      }
    }

    if (ingredientsCtrls.isEmpty) ingredientsCtrls.add(TextEditingController());
    if (stepsCtrls.isEmpty) stepsCtrls.add(TextEditingController());
  }

  Future<void> _loadTagsAndCategories() async {
    final tags = await DatabaseHelper.instance.getTags();
    final categories = List<String>.from(
      await DatabaseHelper.instance.getCategories(),
    );
    categories.remove('الكل');
    if (mounted) {
      setState(() {
        availableTags = tags;
        availableCategories = categories;
      });
    }
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        final bytes = await image.readAsBytes();
        final base64String = base64Encode(bytes);
        setState(() {
          _imgCtrl.text = 'data:image/png;base64,$base64String';
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم رفع الصورة بنجاح!'),
              backgroundColor: AppTheme.primaryColor,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  void _saveMeal() async {
    final meal = MealModel(
      id: widget.meal?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameCtrl.text.isNotEmpty ? _nameCtrl.text : 'وجبة جديدة',
      imageUrl: _imgCtrl.text.isNotEmpty
          ? _imgCtrl.text
          : 'https://via.placeholder.com/400x300',
      rating: widget.meal?.rating ?? 5.0,
      calories: int.tryParse(_calCtrl.text) ?? 0,
      prepTime: int.tryParse(_timeCtrl.text) ?? 0,
      difficulty: widget.meal?.difficulty ?? 'متوسط',
      isVegan: isVegan,
      isHealthy: isHealthy,
      isFavorite: widget.meal?.isFavorite ?? false,
      ingredients: ingredientsCtrls
          .map((c) => c.text)
          .where((t) => t.isNotEmpty)
          .toList(),
      instructions: stepsCtrls
          .map((c) => c.text)
          .where((t) => t.isNotEmpty)
          .toList(),
      tags: selectedTags,
    );

    await DatabaseHelper.instance.insertMeal(meal);
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم الحفظ بنجاح، التطبيق مُحدّث الآن'),
          backgroundColor: AppTheme.accentColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 800;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: isMobile
          ? const EdgeInsets.all(16)
          : const EdgeInsets.symmetric(horizontal: 40.0, vertical: 24.0),
      child: Container(
        width: 800,
        height: isMobile ? MediaQuery.of(context).size.height * 0.9 : 600,
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.meal == null ? 'إضافة وجبة جديدة' : 'تعديل الوجبة',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Flex(
                direction: isMobile ? Axis.vertical : Axis.horizontal,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left Column: Basic Info
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            controller: _nameCtrl,
                            decoration: const InputDecoration(
                              labelText: 'اسم الوجبة',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _calCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'السعرات الحرارية',
                                    border: OutlineInputBorder(),
                                  ),
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: TextField(
                                  controller: _timeCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'مدة التحضير (دقيقة)',
                                    border: OutlineInputBorder(),
                                  ),
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _imgCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'رابط الصورة (أو ارفع صورة)',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                onPressed: _pickImage,
                                icon: const Icon(
                                  Icons.upload_file,
                                  color: AppTheme.primaryColor,
                                ),
                                tooltip: 'رفع صورة من الجهاز',
                              ),
                            ],
                          ),
                          if (_imgCtrl.text.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: CustomImage(
                                  imageUrl: _imgCtrl.text,
                                  height: 100,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          const SizedBox(height: 24),
                          const Text(
                            'التصنيفات والفلاتر (اختر ما يناسب الوجبة):',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          if (availableCategories.isNotEmpty) ...[
                            const Text(
                              'التصنيفات:',
                              style: TextStyle(color: Colors.grey),
                            ),
                            Wrap(
                              spacing: 8,
                              children: availableCategories.map((cat) {
                                final isSelected = selectedTags.contains(cat);
                                return FilterChip(
                                  label: Text(cat),
                                  selected: isSelected,
                                  selectedColor: AppTheme.primaryColor
                                      .withOpacity(0.2),
                                  checkmarkColor: AppTheme.primaryColor,
                                  onSelected: (val) {
                                    setState(() {
                                      if (val) {
                                        selectedTags.add(cat);
                                        if (cat == 'نباتي') isVegan = true;
                                      } else {
                                        selectedTags.remove(cat);
                                        if (cat == 'نباتي') isVegan = false;
                                      }
                                    });
                                  },
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 8),
                          ],
                          if (availableTags.isNotEmpty) ...[
                            const Text(
                              'الفلاتر:',
                              style: TextStyle(color: Colors.grey),
                            ),
                            Wrap(
                              spacing: 8,
                              children: availableTags.map((tag) {
                                final isSelected = selectedTags.contains(tag);
                                return FilterChip(
                                  label: Text(tag),
                                  selected: isSelected,
                                  selectedColor: AppTheme.accentColor
                                      .withOpacity(0.2),
                                  checkmarkColor: AppTheme.accentColor,
                                  onSelected: (val) {
                                    setState(() {
                                      if (val) {
                                        selectedTags.add(tag);
                                        if (tag == 'صحي') isHealthy = true;
                                      } else {
                                        selectedTags.remove(tag);
                                        if (tag == 'صحي') isHealthy = false;
                                      }
                                    });
                                  },
                                );
                              }).toList(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: isMobile ? 0 : 32, height: isMobile ? 32 : 0),
                  // Right Column: Dynamic Lists (Builder Pattern inputs)
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'المكونات',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () => setState(
                                  () => ingredientsCtrls.add(
                                    TextEditingController(),
                                  ),
                                ),
                                icon: const Icon(Icons.add),
                                label: const Text('إضافة مكون'),
                              ),
                            ],
                          ),
                          ...ingredientsCtrls.asMap().entries.map(
                            (e) => Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: e.value,
                                      decoration: InputDecoration(
                                        hintText:
                                            'مكون ${e.key + 1} (مثال: كوب دقيق)',
                                        border: const UnderlineInputBorder(),
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.remove_circle_outline,
                                      color: Colors.red,
                                    ),
                                    onPressed: () => setState(
                                      () => ingredientsCtrls.removeAt(e.key),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'الخطوات',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () => setState(
                                  () => stepsCtrls.add(TextEditingController()),
                                ),
                                icon: const Icon(Icons.add),
                                label: const Text('إضافة خطوة'),
                              ),
                            ],
                          ),
                          ...stepsCtrls.asMap().entries.map(
                            (e) => Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: e.value,
                                      decoration: InputDecoration(
                                        hintText: 'الخطوة ${e.key + 1}',
                                        border: const UnderlineInputBorder(),
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.remove_circle_outline,
                                      color: Colors.red,
                                    ),
                                    onPressed: () => setState(
                                      () => stepsCtrls.removeAt(e.key),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _saveMeal,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                ),
                child: const Text(
                  'حفظ ونشر في التطبيق',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
