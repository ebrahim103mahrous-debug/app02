import 'package:flutter/material.dart';
import '../core/patterns/strategy/scoring_strategy.dart';
import '../models/category.dart';
import '../models/question.dart';
import '../main.dart';

class QuizSetupScreen extends StatefulWidget {
  const QuizSetupScreen({Key? key}) : super(key: key);

  @override
  State<QuizSetupScreen> createState() => _QuizSetupScreenState();
}

class _QuizSetupScreenState extends State<QuizSetupScreen> {
  String _difficulty = '\u0633\u0647\u0644';
  double _numQuestions = 5;
  String? _selectedLesson;

  void _showLessonsDialog(BuildContext context, QuizCategory category) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            const Icon(Icons.menu_book_rounded, color: ZekaLiteApp.kAccent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Lessons - ${category.title}',
                style: const TextStyle(fontWeight: FontWeight.w700, color: ZekaLiteApp.kTextPrimary),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: category.lessons.isEmpty
              ? const Text('No lessons available.', style: TextStyle(color: ZekaLiteApp.kTextSecondary))
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: category.lessons.length,
                  itemBuilder: (c, i) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0x1400897B),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0x2600897B)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.bookmark_rounded, size: 18, color: Color(0xB300BCD4)),
                        const SizedBox(width: 10),
                        Expanded(child: Text(category.lessons[i], style: const TextStyle(fontSize: 15, color: ZekaLiteApp.kTextPrimary))),
                      ],
                    ),
                  ),
                ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close', style: TextStyle(color: ZekaLiteApp.kAccent))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final category = ModalRoute.of(context)!.settings.arguments as QuizCategory;
    final size = MediaQuery.of(context).size;

    List<Question> availableQuestions = category.questions;
    if (_selectedLesson != null && _selectedLesson != '\u0627\u0644\u0643\u0644') {
      availableQuestions = availableQuestions.where((q) => q.lessonName == _selectedLesson).toList();
    }
    availableQuestions = availableQuestions.where((q) => q.difficulty == _difficulty).toList();

    List<String> lessonOptions = ['\u0627\u0644\u0643\u0644'];
    lessonOptions.addAll(category.lessons);

    return Scaffold(
      appBar: AppBar(
        title: Text('Setup - ${category.title}'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF0D1B2A), Color(0xFF00695C)], begin: Alignment.centerLeft, end: Alignment.centerRight),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: size.width * 0.06, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (category.lessons.isNotEmpty)
              Center(
                child: GestureDetector(
                  onTap: () => _showLessonsDialog(context, category),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    decoration: BoxDecoration(
                      color: const Color(0x26FFA726),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0x4DFFA726)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.auto_stories_rounded, color: Color(0xCCFFA726)),
                        SizedBox(width: 10),
                        Text('Read Lessons First', style: TextStyle(fontWeight: FontWeight.w700, color: ZekaLiteApp.kWarning, fontSize: 15)),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 28),

            if (category.lessons.isNotEmpty) ...[
              _buildSectionTitle('Select Lesson', Icons.bookmark_border_rounded),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(filled: true, fillColor: ZekaLiteApp.kSurfaceLight, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)),
                dropdownColor: ZekaLiteApp.kSurfaceLight,
                style: const TextStyle(color: ZekaLiteApp.kTextPrimary, fontSize: 15),
                value: _selectedLesson ?? '\u0627\u0644\u0643\u0644',
                items: lessonOptions.map((l) => DropdownMenuItem(value: l, child: Text(l))).toList(),
                onChanged: (v) {
                  setState(() {
                    _selectedLesson = v;
                    List<Question> newAvailable = category.questions;
                    if (v != null && v != '\u0627\u0644\u0643\u0644') newAvailable = newAvailable.where((q) => q.lessonName == v).toList();
                    newAvailable = newAvailable.where((q) => q.difficulty == _difficulty).toList();
                    if (_numQuestions > newAvailable.length) _numQuestions = newAvailable.length.toDouble();
                  });
                },
              ),
              const SizedBox(height: 28),
            ],

            _buildSectionTitle('Difficulty', Icons.tune_rounded),
            const SizedBox(height: 14),
            Row(
              children: ['\u0633\u0647\u0644', '\u0645\u062a\u0648\u0633\u0637', '\u0635\u0639\u0628'].map((level) {
                final isSelected = _difficulty == level;
                final levelColor = level == '\u0633\u0647\u0644' ? ZekaLiteApp.kSuccess : level == '\u0645\u062a\u0648\u0633\u0637' ? ZekaLiteApp.kWarning : ZekaLiteApp.kError;
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _difficulty = level;
                        List<Question> newAvailable = category.questions;
                        if (_selectedLesson != null && _selectedLesson != '\u0627\u0644\u0643\u0644') newAvailable = newAvailable.where((q) => q.lessonName == _selectedLesson).toList();
                        newAvailable = newAvailable.where((q) => q.difficulty == level).toList();
                        if (_numQuestions > newAvailable.length) _numQuestions = newAvailable.length.toDouble();
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: isSelected ? levelColor.withAlpha(38) : ZekaLiteApp.kCardBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: isSelected ? levelColor.withAlpha(128) : const Color(0x1A00897B), width: isSelected ? 2 : 1),
                      ),
                      child: Center(
                        child: Text(level, style: TextStyle(color: isSelected ? levelColor : ZekaLiteApp.kTextSecondary, fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500, fontSize: 15)),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 28),

            _buildSectionTitle('Number of Questions', Icons.format_list_numbered_rounded),
            const SizedBox(height: 8),
            Center(
              child: Text(
                availableQuestions.isEmpty ? '0' : (_numQuestions > availableQuestions.length ? availableQuestions.length : _numQuestions.round()).toString(),
                style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: ZekaLiteApp.kAccent),
              ),
            ),
            SliderTheme(
              data: SliderThemeData(
                activeTrackColor: ZekaLiteApp.kPrimary,
                inactiveTrackColor: const Color(0x2600897B),
                thumbColor: ZekaLiteApp.kAccent,
                overlayColor: const Color(0x2600BCD4),
                trackHeight: 6,
              ),
              child: Slider(
                value: availableQuestions.isEmpty ? 0 : _numQuestions > availableQuestions.length ? availableQuestions.length.toDouble() : _numQuestions,
                min: availableQuestions.isEmpty ? 0 : 1,
                max: availableQuestions.isEmpty ? 0 : (availableQuestions.length.toDouble() > 20 ? 20 : availableQuestions.length.toDouble()),
                divisions: availableQuestions.isEmpty ? 1 : availableQuestions.length,
                label: _numQuestions.round().toString(),
                onChanged: availableQuestions.isEmpty ? null : (value) => setState(() => _numQuestions = value),
              ),
            ),

            if (availableQuestions.isEmpty)
              Container(
                margin: const EdgeInsets.only(top: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: const Color(0x1AEF5350), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0x4DEF5350))),
                child: const Row(
                  children: [
                    Icon(Icons.warning_rounded, color: ZekaLiteApp.kError, size: 20),
                    SizedBox(width: 8),
                    Expanded(child: Text('No questions available. Change difficulty or lesson.', style: TextStyle(color: ZekaLiteApp.kError, fontWeight: FontWeight.w600, fontSize: 13))),
                  ],
                ),
              ),

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 58,
              child: ElevatedButton(
                onPressed: availableQuestions.isEmpty ? null : () {
                  ScoringStrategy strategy;
                  if (_difficulty == '\u0635\u0639\u0628') {
                    strategy = HardScoringStrategy();
                  } else if (_difficulty == '\u0645\u062a\u0648\u0633\u0637') {
                    strategy = MediumScoringStrategy();
                  } else {
                    strategy = EasyScoringStrategy();
                  }
                  Navigator.pushReplacementNamed(context, '/quiz', arguments: {
                    'category': category,
                    'lessonName': _selectedLesson ?? 'General',
                    'questions': availableQuestions,
                    'count': _numQuestions.toInt(),
                    'strategy': strategy,
                  });
                },
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.rocket_launch_rounded, size: 22),
                    SizedBox(width: 10),
                    Text('Start Quiz', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: ZekaLiteApp.kAccent, size: 22),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: ZekaLiteApp.kTextPrimary)),
      ],
    );
  }
}
