import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import '../models/category.dart';
import '../core/patterns/singleton/user_session.dart';
import '../core/providers/quiz_provider.dart';
import '../main.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({Key? key}) : super(key: key);

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  bool _saved = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_saved) {
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      final QuizCategory category = args['category'];
      final String lessonName = args['lessonName'];
      final int correct = args['correct'];
      final int total = args['total'];
      final int score = args['score'];
      final double percentage = total == 0 ? 0 : (correct / total) * 100;
      final session = UserSession();
      if (session.role == 'student') {
        Provider.of<QuizProvider>(context, listen: false).addRecord(
          session.userName, session.grade ?? 'N/A', category.title, lessonName, score, percentage,
        );
      }
      _saved = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final QuizCategory category = args['category'];
    final int correct = args['correct'];
    final int wrong = args['wrong'];
    final int total = args['total'];
    final int score = args['score'];
    final Map<int, Map<String, dynamic>> answers = args['answers'];
    final double percentage = total == 0 ? 0 : (correct / total) * 100;
    final bool passed = percentage >= category.passingPercentage;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Results'),
        automaticallyImplyLeading: false,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF0D1B2A), Color(0xFF00695C)], begin: Alignment.centerLeft, end: Alignment.centerRight)),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: size.width * 0.06, vertical: 24),
        child: Column(
          children: [
            FadeInDown(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: passed ? const Color(0x1E66BB6A) : const Color(0x1EEF5350),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: passed ? const Color(0x4066BB6A) : const Color(0x40EF5350)),
                ),
                child: Column(
                  children: [
                    ZoomIn(
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: passed ? const Color(0x2666BB6A) : const Color(0x26EF5350),
                        ),
                        child: Icon(passed ? Icons.emoji_events_rounded : Icons.refresh_rounded, size: 60, color: passed ? ZekaLiteApp.kSuccess : ZekaLiteApp.kError),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(passed ? 'Excellent!' : 'Try Again!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: passed ? ZekaLiteApp.kSuccess : ZekaLiteApp.kError)),
                    const SizedBox(height: 10),
                    Text(
                      passed ? 'You passed! (${category.passingPercentage}% required)' : 'You need ${category.passingPercentage}% to pass.',
                      style: const TextStyle(fontSize: 14, color: Color(0x9980CBC4)),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            FadeInUp(
              delay: const Duration(milliseconds: 200),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
                decoration: BoxDecoration(color: const Color(0x1400BCD4), borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0x3300BCD4))),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.star_rounded, color: ZekaLiteApp.kWarning, size: 28),
                    const SizedBox(width: 12),
                    Text('Score: $score', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: ZekaLiteApp.kAccent)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            FadeInUp(
              delay: const Duration(milliseconds: 300),
              child: Row(
                children: [
                  _buildStatCard('Correct', correct, ZekaLiteApp.kSuccess, Icons.check_circle_outline_rounded),
                  const SizedBox(width: 12),
                  _buildStatCard('Wrong', wrong, ZekaLiteApp.kError, Icons.cancel_outlined),
                  const SizedBox(width: 12),
                  _buildStatCard('Total', total, ZekaLiteApp.kAccent, Icons.format_list_numbered_rounded),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FadeInUp(
              delay: const Duration(milliseconds: 400),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: ZekaLiteApp.kCardBg, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0x1A00897B))),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Pass Rate', style: TextStyle(color: Color(0x9980CBC4), fontSize: 14)),
                        Text('${percentage.toStringAsFixed(1)}%', style: TextStyle(color: passed ? ZekaLiteApp.kSuccess : ZekaLiteApp.kError, fontSize: 18, fontWeight: FontWeight.w800)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(value: percentage / 100, minHeight: 10, backgroundColor: const Color(0x1A00897B), color: passed ? ZekaLiteApp.kSuccess : ZekaLiteApp.kError),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            FadeInUp(
              delay: const Duration(milliseconds: 500),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity, height: 56,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
                      icon: const Icon(Icons.home_rounded),
                      label: const Text('Go Home', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity, height: 56,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0x6600BCD4)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                      onPressed: () => Navigator.pushNamed(context, '/review', arguments: answers),
                      icon: const Icon(Icons.visibility_rounded, color: ZekaLiteApp.kAccent),
                      label: const Text('Review Answers', style: TextStyle(fontSize: 17, color: ZekaLiteApp.kAccent, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, int value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(color: color.withAlpha(20), borderRadius: BorderRadius.circular(16), border: Border.all(color: color.withAlpha(38))),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 8),
            Text(value.toString(), style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: color)),
            const SizedBox(height: 4),
            Text(title, style: const TextStyle(fontSize: 12, color: Color(0x8080CBC4))),
          ],
        ),
      ),
    );
  }
}
