import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/providers/quiz_provider.dart';

class StudentRecordsScreen extends StatefulWidget {
  const StudentRecordsScreen({Key? key}) : super(key: key);

  @override
  _StudentRecordsScreenState createState() => _StudentRecordsScreenState();
}

class _StudentRecordsScreenState extends State<StudentRecordsScreen> {
  String _selectedGrade = 'الكل';
  String _selectedCategory = 'الكل';

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuizProvider>(context);
    
    // Get unique grades and categories for filters
    Set<String> grades = {'الكل'};
    Set<String> categories = {'الكل'};
    
    for (var r in provider.studentRecords) {
      grades.add(r['grade']);
      categories.add(r['categoryName']);
    }

    // Filter records
    List<Map<String, dynamic>> filteredRecords = provider.studentRecords.where((r) {
      bool gradeMatch = _selectedGrade == 'الكل' || r['grade'] == _selectedGrade;
      bool catMatch = _selectedCategory == 'الكل' || r['categoryName'] == _selectedCategory;
      return gradeMatch && catMatch;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('سجلات الطلاب'), flexibleSpace: Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [Colors.deepPurple, Colors.purpleAccent])))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'تصفية بالصف', border: OutlineInputBorder()),
                    value: _selectedGrade,
                    items: grades.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                    onChanged: (v) => setState(() => _selectedGrade = v!),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'تصفية بالمادة', border: OutlineInputBorder()),
                    value: _selectedCategory,
                    items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (v) => setState(() => _selectedCategory = v!),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: filteredRecords.isEmpty 
              ? const Center(child: Text('لا توجد سجلات مطابقة'))
              : ListView.builder(
                  itemCount: filteredRecords.length,
                  itemBuilder: (ctx, i) {
                    final r = filteredRecords[i];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                      child: ListTile(
                        leading: CircleAvatar(backgroundColor: r['percentage'] >= 50 ? Colors.green : Colors.red, child: Text('${r['score']}', style: const TextStyle(color: Colors.white))),
                        title: Text('${r['studentName']} - ${r['lessonName']}'),
                        subtitle: Text('المادة: ${r['categoryName']} | الصف: ${r['grade']} | النسبة: ${r['percentage'].toStringAsFixed(1)}%'),
                        trailing: Text('${r['date'].day}/${r['date'].month}/${r['date'].year}'),
                      ),
                    );
                  },
                ),
          )
        ],
      ),
    );
  }
}
