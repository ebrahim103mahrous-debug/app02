import '../../models/user_model.dart';

// ============================================================
// SINGLETON PATTERN - Session Manager
// يضمن وجود session واحدة فقط للمستخدم في كامل التطبيق
// ============================================================
class SessionManager {
  // Private static instance - الـ instance الوحيد
  static SessionManager? _instance;

  // Private constructor
  SessionManager._internal();

  // Factory constructor that returns the same instance
  static SessionManager get instance {
    _instance ??= SessionManager._internal();
    return _instance!;
  }

  // Session data
  UserModel? _currentUser;
  String? _accessToken;
  bool _isInitialized = false;

  // Getters
  UserModel? get currentUser => _currentUser;
  String? get accessToken => _accessToken;
  bool get isLoggedIn => _currentUser != null && _accessToken != null;
  bool get isInitialized => _isInitialized;

  // Initialize the session manager
  void initialize() {
    _isInitialized = true;
  }

  // Set current user session
  void setSession({
    required UserModel user,
    required String token,
  }) {
    _currentUser = user;
    _accessToken = token;
  }

  // Update user data
  void updateUser(UserModel user) {
    _currentUser = user;
  }

  // Clear session on logout
  void clearSession() {
    _currentUser = null;
    _accessToken = null;
  }

  // Get current user ID safely
  String? get currentUserId => _currentUser?.id;
}
