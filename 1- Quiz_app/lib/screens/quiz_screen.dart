import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import '../core/patterns/observer/timer_observer.dart';
import '../core/patterns/strategy/scoring_strategy.dart';
import '../models/question.dart';
import '../models/category.dart';
import '../core/patterns/singleton/user_session.dart';
import '../core/providers/quiz_provider.dart';
import '../main.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({Key? key}) : super(key: key);

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _currentIndex = 0;
  String? _selectedAnswer;
  bool _isAnswered = false;
  int _correctCount = 0;
  int _wrongCount = 0;
  List<Question> _questions = [];
  late ScoringStrategy _scoringStrategy;
  final Map<int, Map<String, dynamic>> _userAnswers = {};
  late QuizCategory _category;
  late String _lessonName;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_questions.isEmpty) {
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
      if (args != null) {
        _category = args['category'];
        _lessonName = args['lessonName'];
        final int count = args['count'] ?? 5;
        _scoringStrategy = args['strategy'] as ScoringStrategy? ?? EasyScoringStrategy();
        List<Question> passedQuestions = args['questions'];
        passedQuestions.shuffle();
        _questions = passedQuestions.take(count).toList();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Provider.of<QuizTimer>(context, listen: false).startTimer(_category.quizTimeSeconds);
        });
      }
    }
  }

  void _submitAnswer(String answer) {
    if (_isAnswered) return;
    setState(() {
      _selectedAnswer = answer;
      _isAnswered = true;
      Provider.of<QuizTimer>(context, listen: false).stopTimer();
      bool isCorrect = _questions[_currentIndex].checkAnswer(answer);
      if (isCorrect) { _correctCount++; } else { _wrongCount++; }
      _userAnswers[_currentIndex] = {'question': _questions[_currentIndex], 'selected': answer, 'isCorrect': isCorrect};
    });
  }

  void _nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      setState(() { _currentIndex++; _selectedAnswer = null; _isAnswered = false; });
      Provider.of<QuizTimer>(context, listen: false).startTimer(_category.quizTimeSeconds);
    } else {
      int score = _scoringStrategy.calculateScore(_correctCount, _wrongCount);
      final session = UserSession();
      session.totalScore += score;
      session.quizzesPassed += 1;
      Provider.of<QuizProvider>(context, listen: false).updateUserScore(session.userName, score, 1);
      Navigator.pushReplacementNamed(context, '/results', arguments: {
        'category': _category, 'lessonName': _lessonName, 'score': score,
        'correct': _correctCount, 'wrong': _wrongCount, 'total': _questions.length, 'answers': _userAnswers,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return const Scaffold(body: Center(child: Text('No questions', style: TextStyle(color: Color(0x8080CBC4)))));
    }

    final timer = Provider.of<QuizTimer>(context);
    if (timer.isTimeUp && !_isAnswered) {
      WidgetsBinding.instance.addPostFrameCallback((_) { _submitAnswer("Time up"); });
    }

    final question = _questions[_currentIndex];
    final progress = (_currentIndex + 1) / _questions.length;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: Text('Q ${_currentIndex + 1} / ${_questions.length}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
        automaticallyImplyLeading: false,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF0D1B2A), Color(0xFF00695C)], begin: Alignment.centerLeft, end: Alignment.centerRight)),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: size.width * 0.05, vertical: 16),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(value: progress, minHeight: 8, backgroundColor: const Color(0x1E00897B), color: ZekaLiteApp.kAccent),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Time Left', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0x8080CBC4))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: timer.timeLeft < 10 ? const Color(0x26EF5350) : const Color(0x1E00897B),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: timer.timeLeft < 10 ? const Color(0x66EF5350) : const Color(0x3300897B)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.timer_outlined, size: 18, color: timer.timeLeft < 10 ? ZekaLiteApp.kError : ZekaLiteApp.kAccent),
                      const SizedBox(width: 6),
                      Text('${timer.timeLeft}s', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: timer.timeLeft < 10 ? ZekaLiteApp.kError : ZekaLiteApp.kAccent)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(24),
              width: double.infinity,
              decoration: BoxDecoration(
                color: ZekaLiteApp.kCardBg,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0x3300897B)),
              ),
              child: Text(question.text, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: ZekaLiteApp.kTextPrimary, height: 1.5), textAlign: TextAlign.center),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.builder(
                physics: const BouncingScrollPhysics(),
                itemCount: question.options.length,
                itemBuilder: (context, index) {
                  final option = question.options[index];
                  Color bgColor = ZekaLiteApp.kCardBg;
                  Color borderColor = const Color(0x1E00897B);
                  Color textColor = ZekaLiteApp.kTextPrimary;
                  IconData? trailingIcon;
                  Color iconColor = Colors.transparent;

                  if (_isAnswered) {
                    if (option == question.correctAnswer) {
                      bgColor = const Color(0x2666BB6A); borderColor = const Color(0x8066BB6A);
                      textColor = ZekaLiteApp.kSuccess; trailingIcon = Icons.check_circle_rounded; iconColor = ZekaLiteApp.kSuccess;
                    } else if (option == _selectedAnswer) {
                      bgColor = const Color(0x26EF5350); borderColor = const Color(0x80EF5350);
                      textColor = ZekaLiteApp.kError; trailingIcon = Icons.cancel_rounded; iconColor = ZekaLiteApp.kError;
                    }
                  }

                  return FadeInUp(
                    key: ValueKey('$_currentIndex-$index'),
                    delay: Duration(milliseconds: 80 * index),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _submitAnswer(option),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                            decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor, width: 1.5)),
                            child: Row(
                              children: [
                                Container(
                                  width: 36, height: 36,
                                  decoration: BoxDecoration(
                                    color: _isAnswered && option == question.correctAnswer ? const Color(0x3366BB6A) : const Color(0x1A00BCD4),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Center(child: Text(String.fromCharCode(65 + index), style: TextStyle(color: _isAnswered && option == question.correctAnswer ? ZekaLiteApp.kSuccess : ZekaLiteApp.kAccent, fontWeight: FontWeight.w800, fontSize: 15))),
                                ),
                                const SizedBox(width: 14),
                                Expanded(child: Text(option, style: TextStyle(fontSize: 16, color: textColor, fontWeight: FontWeight.w600))),
                                if (trailingIcon != null) Icon(trailingIcon, color: iconColor, size: 22),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            if (_isAnswered)
              FadeInUp(
                child: SizedBox(
                  width: double.infinity, height: 56,
                  child: ElevatedButton(
                    onPressed: _nextQuestion,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(_currentIndex == _questions.length - 1 ? 'Finish' : 'Next', style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.w800)),
                        const SizedBox(width: 8),
                        Icon(_currentIndex == _questions.length - 1 ? Icons.flag_rounded : Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                      ],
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
