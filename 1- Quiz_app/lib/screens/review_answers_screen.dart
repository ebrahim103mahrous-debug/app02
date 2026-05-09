import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../models/question.dart';
import '../main.dart';

class ReviewAnswersScreen extends StatelessWidget {
  const ReviewAnswersScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final answers = ModalRoute.of(context)!.settings.arguments as Map<int, Map<String, dynamic>>;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Review Answers'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF0D1B2A), Color(0xFF00695C)], begin: Alignment.centerLeft, end: Alignment.centerRight)),
        ),
      ),
      body: ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: size.width * 0.05, vertical: 20),
        physics: const BouncingScrollPhysics(),
        itemCount: answers.length,
        itemBuilder: (context, index) {
          final data = answers[index]!;
          final Question question = data['question'];
          final String selected = data['selected'];
          final bool isCorrect = data['isCorrect'];

          return FadeInUp(
            delay: Duration(milliseconds: 80 * index),
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: ZekaLiteApp.kCardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isCorrect ? const Color(0x3366BB6A) : const Color(0x33EF5350)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: isCorrect ? const Color(0x1466BB6A) : const Color(0x14EF5350),
                      borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(
                            color: isCorrect ? const Color(0x2666BB6A) : const Color(0x26EF5350),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(child: Text('${index + 1}', style: TextStyle(color: isCorrect ? ZekaLiteApp.kSuccess : ZekaLiteApp.kError, fontWeight: FontWeight.w800, fontSize: 15))),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(question.text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: ZekaLiteApp.kTextPrimary))),
                        Icon(isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded, color: isCorrect ? ZekaLiteApp.kSuccess : ZekaLiteApp.kError, size: 22),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: isCorrect ? const Color(0x1466BB6A) : const Color(0x14EF5350),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.person_rounded, size: 16, color: isCorrect ? ZekaLiteApp.kSuccess : ZekaLiteApp.kError),
                              const SizedBox(width: 8),
                              Expanded(child: Text('Your answer: $selected', style: TextStyle(fontSize: 14, color: isCorrect ? ZekaLiteApp.kSuccess : ZekaLiteApp.kError, fontWeight: FontWeight.w700))),
                            ],
                          ),
                        ),
                        if (!isCorrect) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(color: const Color(0x1466BB6A), borderRadius: BorderRadius.circular(12)),
                            child: Row(
                              children: [
                                const Icon(Icons.lightbulb_rounded, size: 16, color: Color(0xCC66BB6A)),
                                const SizedBox(width: 8),
                                Expanded(child: Text('Correct: ${question.correctAnswer}', style: const TextStyle(fontSize: 14, color: Color(0xE666BB6A), fontWeight: FontWeight.w700))),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
