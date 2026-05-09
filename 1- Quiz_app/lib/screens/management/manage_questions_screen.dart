import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/providers/quiz_provider.dart';
import '../../models/category.dart';
import '../../core/patterns/factory/question_factory.dart';
import '../../models/question.dart';
import '../../main.dart';

class ManageQuestionsScreen extends StatefulWidget {
  const ManageQuestionsScreen({Key? key}) : super(key: key);

  @override
  State<ManageQuestionsScreen> createState() => _ManageQuestionsScreenState();
}

class _ManageQuestionsScreenState extends State<ManageQuestionsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  void _showAddEditQuestionDialog(BuildContext context, QuizCategory category, QuizProvider provider, {int? editIndex, String? defaultLesson}) {
    final bool isEdit = editIndex != null;
    final Question? existingQ = isEdit ? category.questions[editIndex] : null;
    String type = existingQ != null && existingQ.options.length == 2 && existingQ.options.contains('True') ? 'true_false' : 'multiple_choice';
    final textController = TextEditingController(text: existingQ?.text ?? '');
    final option1Controller = TextEditingController(text: isEdit && type == 'multiple_choice' && existingQ!.options.isNotEmpty ? existingQ.options[0] : '');
    final option2Controller = TextEditingController(text: isEdit && type == 'multiple_choice' && existingQ!.options.length > 1 ? existingQ.options[1] : '');
    final option3Controller = TextEditingController(text: isEdit && type == 'multiple_choice' && existingQ!.options.length > 2 ? existingQ.options[2] : '');
    final option4Controller = TextEditingController(text: isEdit && type == 'multiple_choice' && existingQ!.options.length > 3 ? existingQ.options[3] : '');
    String? correctAnswerMCQ = (isEdit && type == 'multiple_choice') ? existingQ!.correctAnswer : null;
    String correctAnswerTF = (isEdit && type == 'true_false') ? existingQ!.correctAnswer : 'True';
    String difficulty = existingQ?.difficulty ?? '\u0645\u062a\u0648\u0633\u0637';
    String? lessonName = existingQ?.lessonName ?? defaultLesson;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          List<String> getValidOptions() {
            return [
              if (option1Controller.text.isNotEmpty) option1Controller.text,
              if (option2Controller.text.isNotEmpty) option2Controller.text,
              if (option3Controller.text.isNotEmpty) option3Controller.text,
              if (option4Controller.text.isNotEmpty) option4Controller.text,
            ];
          }
          return AlertDialog(
            title: Row(children: [
              Icon(isEdit ? Icons.edit_rounded : Icons.add_box_rounded, color: ZekaLiteApp.kAccent),
              const SizedBox(width: 10),
              Text(isEdit ? 'Edit Question' : 'Add Question', style: const TextStyle(fontWeight: FontWeight.w700, color: ZekaLiteApp.kTextPrimary)),
            ]),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!isEdit) DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Type', prefixIcon: Icon(Icons.category_rounded, color: ZekaLiteApp.kAccent)),
                    dropdownColor: ZekaLiteApp.kSurfaceLight, style: const TextStyle(color: ZekaLiteApp.kTextPrimary), value: type,
                    items: const [DropdownMenuItem(value: 'multiple_choice', child: Text('Multiple Choice')), DropdownMenuItem(value: 'true_false', child: Text('True/False'))],
                    onChanged: (v) => setState(() => type = v!),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(controller: textController, style: const TextStyle(color: ZekaLiteApp.kTextPrimary), decoration: const InputDecoration(labelText: 'Question text', prefixIcon: Icon(Icons.help_outline_rounded, color: ZekaLiteApp.kAccent))),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(child: DropdownButtonFormField<String>(
                      decoration: const InputDecoration(labelText: 'Difficulty'),
                      dropdownColor: ZekaLiteApp.kSurfaceLight, style: const TextStyle(color: ZekaLiteApp.kTextPrimary), value: difficulty,
                      items: const [DropdownMenuItem(value: '\u0633\u0647\u0644', child: Text('Easy')), DropdownMenuItem(value: '\u0645\u062a\u0648\u0633\u0637', child: Text('Medium')), DropdownMenuItem(value: '\u0635\u0639\u0628', child: Text('Hard'))],
                      onChanged: (v) => setState(() => difficulty = v!),
                    )),
                    const SizedBox(width: 10),
                    if (category.lessons.isNotEmpty) Expanded(child: DropdownButtonFormField<String>(
                      decoration: const InputDecoration(labelText: 'Lesson'),
                      dropdownColor: ZekaLiteApp.kSurfaceLight, style: const TextStyle(color: ZekaLiteApp.kTextPrimary),
                      value: category.lessons.contains(lessonName) ? lessonName : null,
                      items: category.lessons.map((l) => DropdownMenuItem(value: l, child: Text(l))).toList(),
                      onChanged: (v) => setState(() => lessonName = v),
                    )),
                  ]),
                  const SizedBox(height: 12),
                  if (type == 'multiple_choice') ...[
                    TextFormField(controller: option1Controller, style: const TextStyle(color: ZekaLiteApp.kTextPrimary), decoration: const InputDecoration(labelText: 'Option 1'), onChanged: (v) => setState(() {})),
                    const SizedBox(height: 8),
                    TextFormField(controller: option2Controller, style: const TextStyle(color: ZekaLiteApp.kTextPrimary), decoration: const InputDecoration(labelText: 'Option 2'), onChanged: (v) => setState(() {})),
                    const SizedBox(height: 8),
                    TextFormField(controller: option3Controller, style: const TextStyle(color: ZekaLiteApp.kTextPrimary), decoration: const InputDecoration(labelText: 'Option 3'), onChanged: (v) => setState(() {})),
                    const SizedBox(height: 8),
                    TextFormField(controller: option4Controller, style: const TextStyle(color: ZekaLiteApp.kTextPrimary), decoration: const InputDecoration(labelText: 'Option 4'), onChanged: (v) => setState(() {})),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(labelText: 'Correct Answer'), dropdownColor: ZekaLiteApp.kSurfaceLight, style: const TextStyle(color: ZekaLiteApp.kTextPrimary),
                      value: getValidOptions().contains(correctAnswerMCQ) ? correctAnswerMCQ : null,
                      items: getValidOptions().map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                      onChanged: (v) => setState(() => correctAnswerMCQ = v),
                    ),
                  ],
                  if (type == 'true_false') DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Correct Answer'), dropdownColor: ZekaLiteApp.kSurfaceLight, style: const TextStyle(color: ZekaLiteApp.kTextPrimary), value: correctAnswerTF,
                    items: const [DropdownMenuItem(value: 'True', child: Text('True')), DropdownMenuItem(value: 'False', child: Text('False'))],
                    onChanged: (v) => setState(() => correctAnswerTF = v!),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel', style: TextStyle(color: ZekaLiteApp.kTextSecondary))),
              ElevatedButton(
                onPressed: () {
                  if (textController.text.isNotEmpty) {
                    final String correctAns = type == 'multiple_choice' ? (correctAnswerMCQ ?? '') : correctAnswerTF;
                    if (correctAns.isEmpty) return;
                    final qData = { 'type': type, 'text': textController.text, 'correctAnswer': correctAns, 'difficulty': difficulty, 'lessonName': lessonName, if (type == 'multiple_choice') 'options': [option1Controller.text, option2Controller.text, option3Controller.text, option4Controller.text] };
                    final newQ = QuestionFactory.createQuestion(qData);
                    if (isEdit) { provider.updateQuestion(category.id, editIndex, newQ); } else { provider.addQuestionToCategory(category.id, newQ); }
                    Navigator.pop(ctx);
                  }
                },
                child: Text(isEdit ? 'Update' : 'Save'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showLessonsDialog(BuildContext context, QuizCategory category, QuizProvider provider) {
    List<String> currentLessons = List.from(category.lessons);
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          final lessonController = TextEditingController();
          return AlertDialog(
            title: const Row(children: [Icon(Icons.menu_book_rounded, color: ZekaLiteApp.kAccent), SizedBox(width: 10), Text('Manage Lessons', style: TextStyle(fontWeight: FontWeight.w700, color: ZekaLiteApp.kTextPrimary))]),
            content: SizedBox(
              width: double.maxFinite,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Row(children: [
                  Expanded(child: TextField(controller: lessonController, style: const TextStyle(color: ZekaLiteApp.kTextPrimary), decoration: const InputDecoration(labelText: 'New lesson'))),
                  const SizedBox(width: 8),
                  IconButton(icon: const Icon(Icons.add_circle_rounded, color: ZekaLiteApp.kAccent), onPressed: () { if (lessonController.text.isNotEmpty) { setState(() => currentLessons.add(lessonController.text)); lessonController.clear(); } }),
                ]),
                const SizedBox(height: 12),
                Expanded(child: ListView.builder(shrinkWrap: true, itemCount: currentLessons.length, itemBuilder: (c, i) => Container(
                  margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(color: const Color(0x0F00897B), borderRadius: BorderRadius.circular(10)),
                  child: Row(children: [Expanded(child: Text(currentLessons[i], style: const TextStyle(color: ZekaLiteApp.kTextPrimary))), IconButton(icon: const Icon(Icons.delete_outline_rounded, color: Color(0xB3EF5350), size: 20), onPressed: () => setState(() => currentLessons.removeAt(i)), constraints: const BoxConstraints(), padding: EdgeInsets.zero)]),
                ))),
              ]),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel', style: TextStyle(color: ZekaLiteApp.kTextSecondary))),
              ElevatedButton(onPressed: () { provider.updateLessons(category.id, currentLessons); Navigator.pop(ctx); }, child: const Text('Save')),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final category = ModalRoute.of(context)!.settings.arguments as QuizCategory;
    final provider = Provider.of<QuizProvider>(context);
    final currentCat = provider.categories.firstWhere((c) => c.id == category.id, orElse: () => category);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: Text('Content: ${currentCat.title}'),
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF0D1B2A), Color(0xFF00695C)], begin: Alignment.centerLeft, end: Alignment.centerRight))),
        bottom: TabBar(controller: _tabController, indicatorColor: ZekaLiteApp.kAccent, indicatorWeight: 3, labelColor: Colors.white, unselectedLabelColor: Colors.white54, tabs: const [Tab(icon: Icon(Icons.quiz_rounded), text: 'Questions'), Tab(icon: Icon(Icons.menu_book_rounded), text: 'Lessons')]),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          currentCat.questions.isEmpty
              ? const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.quiz_rounded, size: 50, color: Color(0x4D80CBC4)), SizedBox(height: 12), Text('No questions', style: TextStyle(color: Color(0x8080CBC4)))]))
              : ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: size.width * 0.04, vertical: 14),
                  itemCount: currentCat.questions.length,
                  itemBuilder: (ctx, index) {
                    final q = currentCat.questions[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(color: ZekaLiteApp.kCardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0x1A00897B))),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        leading: Container(width: 36, height: 36, decoration: BoxDecoration(color: const Color(0x1E00BCD4), borderRadius: BorderRadius.circular(10)), child: Center(child: Text('${index + 1}', style: const TextStyle(color: ZekaLiteApp.kAccent, fontWeight: FontWeight.w800)))),
                        title: Text(q.text, style: const TextStyle(fontWeight: FontWeight.w600, color: ZekaLiteApp.kTextPrimary, fontSize: 14)),
                        subtitle: Text('Answer: ${q.correctAnswer}', style: const TextStyle(color: ZekaLiteApp.kSuccess, fontSize: 12)),
                        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                          IconButton(icon: const Icon(Icons.edit_rounded, color: ZekaLiteApp.kAccent, size: 20), onPressed: () => _showAddEditQuestionDialog(context, currentCat, provider, editIndex: index), constraints: const BoxConstraints(), padding: const EdgeInsets.all(6)),
                          IconButton(icon: const Icon(Icons.delete_outline_rounded, color: Color(0xB3EF5350), size: 20), onPressed: () => provider.deleteQuestion(currentCat.id, index), constraints: const BoxConstraints(), padding: const EdgeInsets.all(6)),
                        ]),
                      ),
                    );
                  },
                ),
          Column(children: [
            const SizedBox(height: 20),
            ElevatedButton.icon(onPressed: () => _showLessonsDialog(context, currentCat, provider), icon: const Icon(Icons.edit_rounded), label: const Text('Manage Lessons')),
            Expanded(
              child: currentCat.lessons.isEmpty
                  ? const Center(child: Text('No lessons', style: TextStyle(color: Color(0x8080CBC4))))
                  : ListView.builder(
                      padding: EdgeInsets.symmetric(horizontal: size.width * 0.04, vertical: 14),
                      itemCount: currentCat.lessons.length,
                      itemBuilder: (ctx, index) => Container(
                        margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: ZekaLiteApp.kCardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0x1A00897B))),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [const Icon(Icons.bookmark_rounded, size: 18, color: Color(0xB300BCD4)), const SizedBox(width: 8), Expanded(child: Text(currentCat.lessons[index], style: const TextStyle(fontSize: 15, color: ZekaLiteApp.kTextPrimary, fontWeight: FontWeight.w600)))]),
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(onPressed: () { _tabController.animateTo(0); _showAddEditQuestionDialog(context, currentCat, provider, defaultLesson: currentCat.lessons[index]); }, icon: const Icon(Icons.add_task_rounded, color: ZekaLiteApp.kAccent, size: 18), label: const Text('Add question for this lesson', style: TextStyle(color: ZekaLiteApp.kAccent, fontWeight: FontWeight.w600, fontSize: 13))),
                          ),
                        ]),
                      ),
                    ),
            ),
          ]),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () { if (_tabController.index == 0) { _showAddEditQuestionDialog(context, currentCat, provider); } else { _showLessonsDialog(context, currentCat, provider); } },
        icon: const Icon(Icons.add_rounded), label: const Text('Add', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }
}
