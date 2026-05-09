import 'question.dart';

/// نموذج يمثل المادة (الفئة) الدراسية في النظام.
/// كل مادة مرتبطة بصف دراسي وتحتوي على قائمة من الدروس والأسئلة.
class QuizCategory {
  /// المعرف الفريد للمادة (UUID).
  String id;

  /// اسم المادة الدراسية (مثل: رياضيات، برمجة).
  String title;

  /// اسم أيقونة المادة التي ستُعرض في الواجهة (مثل: book, code).
  String iconName;

  /// لغة المادة (مثل: ar, en). الافتراضي هو 'ar'.
  String language;

  /// الصف الدراسي المرتبط بهذه المادة (مثل: الصف الأول).
  String grade;

  /// قائمة بجميع الأسئلة التي تندرج تحت هذه المادة.
  List<Question> questions;

  /// قائمة بأسماء الدروس المقسمة داخل هذه المادة.
  List<String> lessons;

  /// النسبة المئوية المطلوبة كحد أدنى لاجتياز اختبار في هذه المادة.
  int passingPercentage;

  /// الوقت المخصص لكل سؤال داخل الاختبار بالثواني.
  int quizTimeSeconds;

  /// منشئ كائن المادة مع تحديد القيم الافتراضية وتمرير المتغيرات الضرورية.
  QuizCategory({
    required this.id,
    required this.title,
    required this.iconName,
    this.language = 'ar',
    required this.grade,
    required this.questions,
    this.lessons = const [],
    this.passingPercentage = 50,
    this.quizTimeSeconds = 30,
  });

  /// دالة تحويل بيانات المادة (بما فيها الأسئلة) إلى صيغة JSON لحفظها الدائم في الذاكرة.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'iconName': iconName,
      'language': language,
      'grade': grade,
      'questions': questions.map((q) => q.toJson()).toList(),
      'lessons': lessons,
      'passingPercentage': passingPercentage,
      'quizTimeSeconds': quizTimeSeconds,
    };
  }

  /// دالة مصنع (Factory) لإنشاء كائن مادة من بيانات JSON مسترجعة من الذاكرة.
  /// تتطلب دالة وسيطة لإنشاء الأسئلة بناءً على نوعها (QuestionFactory).
  factory QuizCategory.fromJson(Map<String, dynamic> json, Question Function(Map<String, dynamic>) questionCreator) {
    return QuizCategory(
      id: json['id'],
      title: json['title'],
      iconName: json['iconName'],
      language: json['language'] ?? 'ar',
      grade: json['grade'] ?? 'الصف الأول',
      // تحويل قائمة خرائط JSON للأسئلة إلى كائنات أسئلة حقيقية
      questions: (json['questions'] as List).map((qData) => questionCreator(Map<String, dynamic>.from(qData))).toList(),
      lessons: List<String>.from(json['lessons'] ?? []),
      passingPercentage: json['passingPercentage'] ?? 50,
      quizTimeSeconds: json['quizTimeSeconds'] ?? 30,
    );
  }
}
