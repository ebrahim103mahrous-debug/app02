class UserSession {
  static final UserSession _instance = UserSession._internal();

  factory UserSession() {
    return _instance;
  }

  UserSession._internal();

  String userName = '';
  String role = 'student'; // 'admin' or 'student'
  String? grade; // 'الأول', 'الثاني', etc.
  int totalScore = 0;
  int quizzesPassed = 0;

  void clearSession() {
    userName = '';
    role = 'student';
    grade = null;
    totalScore = 0;
    quizzesPassed = 0;
  }
}
