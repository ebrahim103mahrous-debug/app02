import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import '../../core/providers/quiz_provider.dart';
import '../../models/category.dart';
import '../../main.dart';

class ManageCategoriesScreen extends StatelessWidget {
  const ManageCategoriesScreen({Key? key}) : super(key: key);

  void _showAddEditCategoryDialog(BuildContext context, QuizProvider provider, {QuizCategory? category}) {
    final titleController = TextEditingController(text: category?.title ?? '');
    String language = category?.language ?? 'ar';
    String iconName = category?.iconName ?? 'quiz';
    final passController = TextEditingController(text: category?.passingPercentage.toString() ?? '50');
    final timeController = TextEditingController(text: category?.quizTimeSeconds.toString() ?? '30');
    String selectedGrade = category?.grade ?? (provider.grades.isNotEmpty ? provider.grades.first : '');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Row(
              children: [
                Icon(category == null ? Icons.add_box_rounded : Icons.edit_rounded, color: ZekaLiteApp.kAccent),
                const SizedBox(width: 10),
                Text(category == null ? 'Add Category' : 'Edit Category', style: const TextStyle(color: ZekaLiteApp.kTextPrimary, fontWeight: FontWeight.w700)),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: titleController, style: const TextStyle(color: ZekaLiteApp.kTextPrimary), decoration: const InputDecoration(labelText: 'Category name', prefixIcon: Icon(Icons.title_rounded, color: ZekaLiteApp.kAccent))),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Language', prefixIcon: Icon(Icons.language_rounded, color: ZekaLiteApp.kAccent)),
                    dropdownColor: ZekaLiteApp.kSurfaceLight, style: const TextStyle(color: ZekaLiteApp.kTextPrimary), value: language,
                    items: const [DropdownMenuItem(value: 'ar', child: Text('Arabic')), DropdownMenuItem(value: 'en', child: Text('English'))],
                    onChanged: (v) => setState(() => language = v!),
                  ),
                  const SizedBox(height: 12),
                  if (provider.grades.isNotEmpty)
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(labelText: 'Grade', prefixIcon: Icon(Icons.school_rounded, color: ZekaLiteApp.kAccent)),
                      dropdownColor: ZekaLiteApp.kSurfaceLight, style: const TextStyle(color: ZekaLiteApp.kTextPrimary),
                      value: provider.grades.contains(selectedGrade) ? selectedGrade : provider.grades.first,
                      items: provider.grades.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                      onChanged: (v) => setState(() => selectedGrade = v!),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: passController, keyboardType: TextInputType.number, style: const TextStyle(color: ZekaLiteApp.kTextPrimary), decoration: const InputDecoration(labelText: 'Pass %'))),
                      const SizedBox(width: 10),
                      Expanded(child: TextField(controller: timeController, keyboardType: TextInputType.number, style: const TextStyle(color: ZekaLiteApp.kTextPrimary), decoration: const InputDecoration(labelText: 'Time (s)'))),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel', style: TextStyle(color: ZekaLiteApp.kTextSecondary))),
              ElevatedButton(
                onPressed: () {
                  if (titleController.text.isNotEmpty && provider.grades.isNotEmpty) {
                    int pass = int.tryParse(passController.text) ?? 50;
                    int time = int.tryParse(timeController.text) ?? 30;
                    if (category == null) {
                      provider.addCategory(QuizCategory(id: DateTime.now().toString(), title: titleController.text, iconName: iconName, language: language, grade: selectedGrade, questions: [], passingPercentage: pass, quizTimeSeconds: time));
                    } else {
                      provider.updateCategory(category.id, titleController.text, language, selectedGrade, pass, time);
                    }
                    Navigator.pop(ctx);
                  }
                },
                child: Text(category == null ? 'Add' : 'Save'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuizProvider>(context);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Categories'),
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF0D1B2A), Color(0xFF00695C)], begin: Alignment.centerLeft, end: Alignment.centerRight))),
      ),
      body: provider.categories.isEmpty
          ? const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.category_rounded, size: 60, color: Color(0x4D80CBC4)), SizedBox(height: 16), Text('No categories yet', style: TextStyle(fontSize: 16, color: Color(0x8080CBC4)))]))
          : ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: size.width * 0.05, vertical: 16),
              itemCount: provider.categories.length,
              itemBuilder: (ctx, index) {
                final cat = provider.categories[index];
                return FadeInUp(
                  delay: Duration(milliseconds: 80 * index),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(color: ZekaLiteApp.kCardBg, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0x1A00897B))),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => Navigator.pushNamed(context, '/manage_questions', arguments: cat),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0x1A00BCD4), borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.dashboard_customize_rounded, color: ZekaLiteApp.kAccent, size: 26)),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(cat.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: ZekaLiteApp.kTextPrimary)),
                                  const SizedBox(height: 4),
                                  Text('Grade: ${cat.grade} | Pass: ${cat.passingPercentage}%', style: const TextStyle(color: Color(0x8080CBC4), fontSize: 12)),
                                  Text('${cat.questions.length} questions', style: const TextStyle(color: ZekaLiteApp.kWarning, fontWeight: FontWeight.w600, fontSize: 12)),
                                ]),
                              ),
                              Column(children: [
                                IconButton(icon: const Icon(Icons.edit_rounded, color: ZekaLiteApp.kAccent, size: 20), onPressed: () => _showAddEditCategoryDialog(context, provider, category: cat), constraints: const BoxConstraints(), padding: const EdgeInsets.all(6)),
                                const SizedBox(height: 4),
                                IconButton(icon: const Icon(Icons.delete_outline_rounded, color: Color(0xB3EF5350), size: 20), onPressed: () => provider.deleteCategory(cat.id), constraints: const BoxConstraints(), padding: const EdgeInsets.all(6)),
                              ]),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => _showAddEditCategoryDialog(context, provider), icon: const Icon(Icons.add_rounded), label: const Text('Add', style: TextStyle(fontWeight: FontWeight.w700))),
    );
  }
}
