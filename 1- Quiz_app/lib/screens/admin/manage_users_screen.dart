import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import '../../core/providers/quiz_provider.dart';
import '../../main.dart';

class ManageUsersScreen extends StatelessWidget {
  const ManageUsersScreen({Key? key}) : super(key: key);

  void _showAddUserDialog(BuildContext context, QuizProvider provider) {
    final usernameController = TextEditingController();
    final passwordController = TextEditingController();
    String grade = provider.grades.isNotEmpty ? provider.grades.first : '';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Row(
              children: [Icon(Icons.person_add_rounded, color: ZekaLiteApp.kAccent), SizedBox(width: 10), Text('Add Student', style: TextStyle(color: ZekaLiteApp.kTextPrimary, fontWeight: FontWeight.w700))],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: usernameController, style: const TextStyle(color: ZekaLiteApp.kTextPrimary), decoration: const InputDecoration(labelText: 'Username', prefixIcon: Icon(Icons.person_outline_rounded, color: ZekaLiteApp.kAccent))),
                const SizedBox(height: 12),
                TextField(controller: passwordController, style: const TextStyle(color: ZekaLiteApp.kTextPrimary), decoration: const InputDecoration(labelText: 'Password', prefixIcon: Icon(Icons.lock_outline_rounded, color: ZekaLiteApp.kAccent))),
                const SizedBox(height: 12),
                if (provider.grades.isNotEmpty)
                  DropdownButtonFormField<String>(
                    value: grade,
                    dropdownColor: ZekaLiteApp.kSurfaceLight,
                    style: const TextStyle(color: ZekaLiteApp.kTextPrimary),
                    decoration: const InputDecoration(labelText: 'Grade', prefixIcon: Icon(Icons.school_rounded, color: ZekaLiteApp.kAccent)),
                    items: provider.grades.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                    onChanged: (v) => setState(() => grade = v!),
                  ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel', style: TextStyle(color: ZekaLiteApp.kTextSecondary))),
              ElevatedButton(
                onPressed: () {
                  if (usernameController.text.isNotEmpty && passwordController.text.isNotEmpty) {
                    provider.addStudent(usernameController.text, passwordController.text, grade);
                    Navigator.pop(ctx);
                  }
                },
                child: const Text('Add'),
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
    final students = provider.users.where((u) => u['role'] == 'student').toList();
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Students'),
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF0D1B2A), Color(0xFF00695C)], begin: Alignment.centerLeft, end: Alignment.centerRight))),
      ),
      body: students.isEmpty
          ? const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.people_outline_rounded, size: 60, color: Color(0x4D80CBC4)), SizedBox(height: 16), Text('No students', style: TextStyle(color: Color(0x8080CBC4), fontSize: 16))]))
          : ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: size.width * 0.05, vertical: 16),
              itemCount: students.length,
              itemBuilder: (ctx, i) {
                final s = students[i];
                return FadeInUp(
                  delay: Duration(milliseconds: 80 * i),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: ZekaLiteApp.kCardBg, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0x1A00897B))),
                    child: Row(
                      children: [
                        Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0x1E42A5F5), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.person_rounded, color: Color(0xFF42A5F5), size: 24)),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(s['username'], style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: ZekaLiteApp.kTextPrimary)),
                            const SizedBox(height: 4),
                            Text('Grade: ${s['grade']}', style: const TextStyle(fontSize: 13, color: Color(0x8080CBC4))),
                          ]),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => _showAddUserDialog(context, provider), icon: const Icon(Icons.person_add_rounded), label: const Text('Add', style: TextStyle(fontWeight: FontWeight.w700))),
    );
  }
}
