import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import '../../core/providers/quiz_provider.dart';
import '../../main.dart';

class ManageGradesScreen extends StatelessWidget {
  const ManageGradesScreen({Key? key}) : super(key: key);

  void _showAddGradeDialog(BuildContext context, QuizProvider provider) {
    final gradeController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(children: [Icon(Icons.school_rounded, color: ZekaLiteApp.kAccent), SizedBox(width: 10), Text('Add Grade', style: TextStyle(color: ZekaLiteApp.kTextPrimary, fontWeight: FontWeight.w700))]),
        content: TextField(controller: gradeController, style: const TextStyle(color: ZekaLiteApp.kTextPrimary), decoration: const InputDecoration(labelText: 'Grade name', prefixIcon: Icon(Icons.class_rounded, color: ZekaLiteApp.kAccent))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel', style: TextStyle(color: ZekaLiteApp.kTextSecondary))),
          ElevatedButton(onPressed: () { if (gradeController.text.trim().isNotEmpty) { provider.addGrade(gradeController.text.trim()); Navigator.pop(ctx); } }, child: const Text('Add')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuizProvider>(context);
    final grades = provider.grades;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Grades'),
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF0D1B2A), Color(0xFF00695C)], begin: Alignment.centerLeft, end: Alignment.centerRight))),
      ),
      body: grades.isEmpty
          ? const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.school_outlined, size: 60, color: Color(0x4D80CBC4)), SizedBox(height: 16), Text('No grades', style: TextStyle(color: Color(0x8080CBC4), fontSize: 16))]))
          : ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: size.width * 0.05, vertical: 16),
              itemCount: grades.length,
              itemBuilder: (ctx, i) => FadeInUp(
                delay: Duration(milliseconds: 80 * i),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: ZekaLiteApp.kCardBg, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0x1A00897B))),
                  child: Row(
                    children: [
                      Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0x1E66BB6A), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.school_rounded, color: ZekaLiteApp.kSuccess, size: 24)),
                      const SizedBox(width: 14),
                      Expanded(child: Text(grades[i], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: ZekaLiteApp.kTextPrimary))),
                      IconButton(icon: const Icon(Icons.delete_outline_rounded, color: Color(0xB3EF5350)), onPressed: () => provider.deleteGrade(grades[i])),
                    ],
                  ),
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => _showAddGradeDialog(context, provider), icon: const Icon(Icons.add_rounded), label: const Text('Add', style: TextStyle(fontWeight: FontWeight.w700))),
    );
  }
}
