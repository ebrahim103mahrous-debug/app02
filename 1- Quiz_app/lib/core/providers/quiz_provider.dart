import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/category.dart';
import '../../models/question.dart';
import '../patterns/factory/question_factory.dart';

/// المزوّد الرئيسي (Provider) المسؤول عن إدارة حالة التطبيق (State Management)
/// وعن عمليات الحفظ والاسترجاع الدائمة في الذاكرة (Persistence).
class QuizProvider extends ChangeNotifier {
  // ==========================================
  // 1. نظام الحسابات والمستخدمين (Auth System)
  // ==========================================
  
  /// كلمة المرور الافتراضية لحساب الإدارة.
  String adminPassword = '123';
  
  /// قائمة بجميع الصفوف الدراسية المتاحة في النظام.
  List<String> grades = ['الصف الأول', 'الصف الثاني', 'الصف الثالث'];

  /// قائمة بجميع مستخدمي النظام (طلاب + مدير).
  List<Map<String, dynamic>> users = [
    {'username': 'admin', 'password': '123', 'role': 'admin', 'grade': null, 'totalScore': 0, 'quizzesPassed': 0},
    {'username': 'طالب1', 'password': '123', 'role': 'student', 'grade': 'الصف الأول', 'totalScore': 0, 'quizzesPassed': 0},
  ];

  /// قائمة لتسجيل إحصائيات وأداء الطلاب في الاختبارات (سجل العلامات).
  List<Map<String, dynamic>> studentRecords = [];

  // ==========================================
  // 2. إدارة المواد والأسئلة (Categories & Data)
  // ==========================================

  /// القائمة الأساسية للمواد الدراسية (تحتوي البيانات التجريبية الأولية).
  List<QuizCategory> _categories = [
    QuizCategory(
      id: '1',
      title: 'برمجة',
      iconName: 'code',
      language: 'ar',
      grade: 'الصف الأول',
      passingPercentage: 60,
      quizTimeSeconds: 20,
      lessons: ['مقدمة في فلاتر'],
      questions: [
        QuestionFactory.createQuestion({
          'type': 'multiple_choice',
          'text': 'ما هو فلاتر (Flutter)؟',
          'options': ['إطار عمل للواجهات', 'قاعدة بيانات', 'محرك ألعاب', 'نظام تشغيل'],
          'correctAnswer': 'إطار عمل للواجهات',
          'lessonName': 'مقدمة في فلاتر',
          'difficulty': 'سهل',
        }),
      ],
    ),
  ];

  /// يتم استدعاء دالة `_loadData` تلقائياً بمجرد تشغيل التطبيق لاسترجاع كل البيانات السابقة.
  QuizProvider() {
    _loadData();
  }

  // ==========================================
  // 3. دوال الذاكرة الدائمة (Persistence Logic)
  // ==========================================

  /// تقوم بجلب البيانات من `SharedPreferences` وتفكيكها من صيغة JSON إلى كائنات حقيقية.
  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    
    adminPassword = prefs.getString('adminPassword') ?? '123';
    
    final gradesStr = prefs.getString('grades');
    if (gradesStr != null) grades = List<String>.from(jsonDecode(gradesStr));
    
    final usersStr = prefs.getString('users');
    if (usersStr != null) {
      List<dynamic> decoded = jsonDecode(usersStr);
      users = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
    }
    
    final recordsStr = prefs.getString('studentRecords');
    if (recordsStr != null) {
      List<dynamic> decoded = jsonDecode(recordsStr);
      studentRecords = decoded.map((e) {
        var map = Map<String, dynamic>.from(e);
        if (map['date'] != null) map['date'] = DateTime.parse(map['date']); // تحويل النص لتاريخ
        return map;
      }).toList();
    }
    
    final categoriesStr = prefs.getString('categories');
    if (categoriesStr != null) {
      List<dynamic> decoded = jsonDecode(categoriesStr);
      _categories = decoded.map((e) => QuizCategory.fromJson(e, QuestionFactory.createQuestion)).toList();
    }
    
    notifyListeners(); // تنبيه جميع الواجهات بتحديث البيانات
  }

  /// تقوم بتشفير كافة الكيانات في النظام (كـ JSON) وحفظها لتجنب فقدانها عند الإغلاق.
  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('adminPassword', adminPassword);
    await prefs.setString('grades', jsonEncode(grades));
    await prefs.setString('users', jsonEncode(users));
    
    var recordsToSave = studentRecords.map((e) {
      var map = Map<String, dynamic>.from(e);
      if (map['date'] != null) map['date'] = (map['date'] as DateTime).toIso8601String(); // تحويل التاريخ لنص
      return map;
    }).toList();
    await prefs.setString('studentRecords', jsonEncode(recordsToSave));
    
    await prefs.setString('categories', jsonEncode(_categories.map((c) => c.toJson()).toList()));
  }

  // ==========================================
  // 4. العمليات الإجرائية (CRUD Operations)
  // ==========================================

  /// إضافة صف دراسي جديد للنظام.
  void addGrade(String grade) {
    if (!grades.contains(grade)) {
      grades.add(grade);
      _saveData();
      notifyListeners();
    }
  }

  /// حذف صف دراسي موجود.
  void deleteGrade(String grade) {
    grades.remove(grade);
    _saveData();
    notifyListeners();
  }

  /// تسجيل حساب طالب جديد بالمقاييس الابتدائية.
  void addStudent(String username, String password, String grade) {
    users.add({'username': username, 'password': password, 'role': 'student', 'grade': grade, 'totalScore': 0, 'quizzesPassed': 0});
    _saveData();
    notifyListeners();
  }

  /// تحديث نقاط الطالب بعد انتهائه من اختبار ناجح.
  void updateUserScore(String username, int additionalScore, int additionalQuizzes) {
    int index = users.indexWhere((u) => u['username'] == username);
    if (index != -1) {
      users[index]['totalScore'] = (users[index]['totalScore'] ?? 0) + additionalScore;
      users[index]['quizzesPassed'] = (users[index]['quizzesPassed'] ?? 0) + additionalQuizzes;
      _saveData();
      notifyListeners();
    }
  }

  /// تحديث وتغيير كلمة المرور الخاصة بحساب الإدارة.
  void updateAdminPassword(String newPassword) {
    adminPassword = newPassword;
    int index = users.indexWhere((u) => u['role'] == 'admin');
    if (index != -1) {
      users[index]['password'] = newPassword;
    }
    _saveData();
    notifyListeners();
  }

  /// إضافة سجل (نتيجة اختبار) لملف الطالب وتاريخ الإدارة.
  void addRecord(String studentName, String grade, String categoryName, String lessonName, int score, double percentage) {
    studentRecords.add({
      'studentName': studentName,
      'grade': grade,
      'categoryName': categoryName,
      'lessonName': lessonName,
      'score': score,
      'percentage': percentage,
      'date': DateTime.now(),
    });
    _saveData();
    notifyListeners();
  }

  /// إرجاع نسخة من قائمة المواد.
  List<QuizCategory> get categories => _categories;

  /// إضافة مادة دراسية جديدة (فئة).
  void addCategory(QuizCategory category) {
    _categories.add(category);
    _saveData();
    notifyListeners();
  }

  /// تحديث خصائص وبيانات مادة دراسية مسجلة مسبقاً.
  void updateCategory(String id, String newTitle, String newLang, String newGrade, int passPercent, int timeSec) {
    int index = _categories.indexWhere((c) => c.id == id);
    if (index != -1) {
      _categories[index].title = newTitle;
      _categories[index].language = newLang;
      _categories[index].grade = newGrade;
      _categories[index].passingPercentage = passPercent;
      _categories[index].quizTimeSeconds = timeSec;
      _saveData();
      notifyListeners();
    }
  }

  /// مسح مادة دراسية بكامل مكوناتها (دروس وأسئلة).
  void deleteCategory(String id) {
    _categories.removeWhere((c) => c.id == id);
    _saveData();
    notifyListeners();
  }

  /// إدراج سؤال جديد تحت مادة دراسية معينة.
  void addQuestionToCategory(String categoryId, Question question) {
    int index = _categories.indexWhere((c) => c.id == categoryId);
    if (index != -1) {
      _categories[index].questions.add(question);
      _saveData();
      notifyListeners();
    }
  }

  /// تعديل بيانات سؤال موجود مسبقاً.
  void updateQuestion(String categoryId, int qIndex, Question newQuestion) {
    int index = _categories.indexWhere((c) => c.id == categoryId);
    if (index != -1) {
      _categories[index].questions[qIndex] = newQuestion;
      _saveData();
      notifyListeners();
    }
  }

  /// إزالة سؤال محدد من قائمة المادة.
  void deleteQuestion(String categoryId, int qIndex) {
    int index = _categories.indexWhere((c) => c.id == categoryId);
    if (index != -1) {
      _categories[index].questions.removeAt(qIndex);
      _saveData();
      notifyListeners();
    }
  }

  /// تحديث قائمة الدروس التابعة لمادة معينة.
  void updateLessons(String categoryId, List<String> newLessons) {
    int index = _categories.indexWhere((c) => c.id == categoryId);
    if (index != -1) {
      _categories[index].lessons = newLessons;
      _saveData();
      notifyListeners();
    }
  }
}
