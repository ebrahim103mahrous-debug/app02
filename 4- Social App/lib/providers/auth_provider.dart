import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../patterns/singleton/session_manager.dart';

// ============================================================
// AUTH PROVIDER
// ============================================================
enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final SessionManager _session = SessionManager.instance;

  AuthStatus _status = AuthStatus.initial;
  String? _errorMessage;
  List<UserModel> _searchResults = [];
  bool _isSearching = false;

  // Getters
  AuthStatus get status => _status;
  String? get errorMessage => _errorMessage;
  UserModel? get currentUser => _session.currentUser;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  List<UserModel> get searchResults => _searchResults;
  bool get isSearching => _isSearching;

  // Initialize - check existing session
  Future<void> initialize() async {
    _setStatus(AuthStatus.loading);
    try {
      final user = await _authService.getCurrentUser();
      if (user != null) {
        _session.setSession(user: user, token: '');
        _setStatus(AuthStatus.authenticated);
      } else {
        _setStatus(AuthStatus.unauthenticated);
      }
    } catch (_) {
      _setStatus(AuthStatus.unauthenticated);
    }
  }

  // Login
  Future<bool> login({
    required String phone,
    required String password,
  }) async {
    _setStatus(AuthStatus.loading);
    _clearError();

    try {
      final user = await _authService.login(phone: phone, password: password);
      _session.setSession(user: user, token: '');
      _setStatus(AuthStatus.authenticated);
      return true;
    } catch (e) {
      _errorMessage = _parseError(e.toString());
      _setStatus(AuthStatus.error);
      return false;
    }
  }

  // Register
  Future<bool> register({
    required String phone,
    required String password,
    required String username,
  }) async {
    _setStatus(AuthStatus.loading);
    _clearError();

    try {
      final user = await _authService.register(
        phone: phone,
        password: password,
        username: username,
      );
      _session.setSession(user: user, token: '');
      _setStatus(AuthStatus.authenticated);
      return true;
    } catch (e) {
      _errorMessage = _parseError(e.toString());
      _setStatus(AuthStatus.error);
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    await _authService.logout();
    _session.clearSession();
    _setStatus(AuthStatus.unauthenticated);
  }

  // Search users
  Future<void> searchUsers(String query) async {
    if (query.trim().isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }

    _isSearching = true;
    notifyListeners();

    try {
      _searchResults = await _authService.searchUsers(query);
    } catch (_) {
      _searchResults = [];
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  // Get all users
  Future<List<UserModel>> getAllUsers() async {
    try {
      return await _authService.getAllUsers();
    } catch (_) {
      return [];
    }
  }

  // Update profile
  Future<bool> updateProfile({
    String? username,
    String? bio,
    String? avatarUrl,
  }) async {
    final userId = _session.currentUserId;
    if (userId == null) return false;

    try {
      final updated = await _authService.updateProfile(
        userId: userId,
        username: username,
        bio: bio,
        avatarUrl: avatarUrl,
      );
      _session.updateUser(updated);
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  // Get user by ID
  Future<UserModel?> getUserById(String userId) async {
    try {
      final data = await _authService.getUserById(userId);
      return data;
    } catch (_) {
      return null;
    }
  }

  // Clear search
  void clearSearch() {
    _searchResults = [];
    notifyListeners();
  }

  void _setStatus(AuthStatus status) {
    _status = status;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  String _parseError(String error) {
    if (error.contains('Invalid login credentials')) {
      return 'رقم الهاتف أو كلمة السر غير صحيحة';
    } else if (error.contains('Email already registered') ||
        error.contains('already registered')) {
      return 'رقم الهاتف مسجل مسبقاً';
    } else if (error.contains('password')) {
      return 'كلمة السر ضعيفة جداً (6 أحرف على الأقل)';
    } else if (error.contains('network') || error.contains('connection')) {
      return 'تعذر الاتصال بالإنترنت';
    }
    return 'حدث خطأ، يرجى المحاولة مجدداً';
  }
}
