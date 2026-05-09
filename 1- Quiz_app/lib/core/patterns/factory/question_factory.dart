import '../../../models/question.dart';

class QuestionFactory {
  static Question createQuestion(Map<String, dynamic> data) {
    String type = data['type'];
    String text = data['text'];
    String correctAnswer = data['correctAnswer'];
    String? lessonName = data['lessonName'];
    String difficulty = data['difficulty'] ?? 'متوسط';

    if (type == 'multiple_choice') {
      List<String> options = List<String>.from(data['options']);
      return MultipleChoiceQuestion(
        text: text,
        options: options,
        correctAnswer: correctAnswer,
        lessonName: lessonName,
        difficulty: difficulty,
      );
    } else if (type == 'true_false') {
      return TrueFalseQuestion(
        text: text,
        correctAnswer: correctAnswer,
        lessonName: lessonName,
        difficulty: difficulty,
      );
    } else {
      throw Exception('نوع السؤال غير معروف');
    }
  }
}
