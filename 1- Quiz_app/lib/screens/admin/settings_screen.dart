import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/providers/quiz_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuizProvider>(context);
    final passwordController = TextEditingController(text: provider.adminPassword);

    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات'), flexibleSpace: Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [Colors.deepPurple, Colors.purpleAccent])))),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('تغيير كلمة مرور الإدارة', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            TextField(
              controller: passwordController,
              decoration: const InputDecoration(labelText: 'كلمة المرور الجديدة', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, foregroundColor: Colors.white),
                onPressed: () {
                  if (passwordController.text.isNotEmpty) {
                    provider.updateAdminPassword(passwordController.text);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تحديث كلمة المرور بنجاح')));
                  }
                },
                child: const Text('حفظ التعديلات'),
              ),
            )
          ],
        ),
      ),
    );
  }
}
