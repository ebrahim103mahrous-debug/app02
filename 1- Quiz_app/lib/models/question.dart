/// نموذج مجرد (Abstract) يمثل البنية الأساسية لأي سؤال في نظام الاختبارات.
/// لا يمكن إنشاء كائن مباشر منه، بل يجب استخدام الكائنات المشتقة منه.
abstract class Question {
  /// النص الفعلي للسؤال الذي سيظهر للطالب.
  final String text;

  /// قائمة الخيارات المتاحة للإجابة.
  final List<String> options;

  /// الإجابة الصحيحة بالضبط (نصياً).
  final String correctAnswer;

  /// نوع السؤال (مثل 'multiple_choice' أو 'true_false').
  final String type;

  /// اسم الدرس الذي ينتمي إليه هذا السؤال (اختياري).
  final String? lessonName;

  /// مستوى صعوبة السؤال (سهل، متوسط، صعب). القيمة الافتراضية 'متوسط'.
  final String difficulty;

  /// منشئ (Constructor) كائن السؤال الأساسي مع المعاملات المطلوبة والاختيارية.
  Question({
    required this.text,
    required this.options,
    required this.correctAnswer,
    required this.type,
    this.lessonName,
    this.difficulty = 'متوسط',
  });

  /// دالة تقوم بتشفير وتحويل الكائن إلى صيغة Map (JSON) 
  /// ليتم تخزينه محلياً عبر SharedPreferences.
  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'options': options,
      'correctAnswer': correctAnswer,
      'type': type,
      'lessonName': lessonName,
      'difficulty': difficulty,
    };
  }

  /// دالة للتحقق مما إذا كانت الإجابة المدخلة تتطابق تماماً مع الإجابة الصحيحة.
  bool checkAnswer(String answer) {
    return answer == correctAnswer;
  }
}

/// نموذج يمثل سؤال "اختيار من متعدد".
/// يرث (Inherits) من نموذج السؤال الأساسي `Question`.
class MultipleChoiceQuestion extends Question {
  /// يقوم بتهيئة سؤال خيارات متعددة وتمرير النوع `multiple_choice` للنموذج الأساسي.
  MultipleChoiceQuestion({
    required String text,
    required List<String> options,
    required String correctAnswer,
    String? lessonName,
    String difficulty = 'متوسط',
  }) : super(
          text: text, 
          options: options, 
          correctAnswer: correctAnswer, 
          type: 'multiple_choice', 
          lessonName: lessonName, 
          difficulty: difficulty
        );
}

/// نموذج يمثل سؤال "صح أم خطأ".
/// يرث من نموذج السؤال الأساسي `Question` ويحدد الخيارات افتراضياً بـ True و False.
class TrueFalseQuestion extends Question {
  /// يقوم بتهيئة سؤال صح/خطأ وتمرير النوع `true_false` للنموذج الأساسي.
  TrueFalseQuestion({
    required String text,
    required String correctAnswer,
    String? lessonName,
    String difficulty = 'متوسط',
  }) : super(
          text: text, 
          options: ['True', 'False'], 
          correctAnswer: correctAnswer, 
          type: 'true_false', 
          lessonName: lessonName, 
          difficulty: difficulty
        );
}
