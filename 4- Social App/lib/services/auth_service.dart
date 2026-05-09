import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';

// ============================================================
// AUTH SERVICE - Phone + Password (No OTP)
// تستخدم الهاتف كـ email بصيغة phone@socialapp.local
// ============================================================
class AuthService {
  final SupabaseClient _client = Supabase.instance.client;

  String _phoneToEmail(String phone) {
    final clean = phone.replaceAll(RegExp(r'[^0-9]'), '');
    return '$clean@socialapp.local';
  }

  // Register new user
  Future<UserModel> register({
    required String phone,
    required String password,
    required String username,
  }) async {
    final email = _phoneToEmail(phone);

    // Create auth user
    final response = await _client.auth.signUp(
      email: email,
      password: password,
    );

    if (response.user == null) {
      throw Exception('فشل إنشاء الحساب');
    }

    final userId = response.user!.id;

    // Create profile in database
    await _client.from('profiles').insert({
      'id': userId,
      'phone': phone,
      'username': username,
      'is_online': true,
      'last_seen': DateTime.now().toIso8601String(),
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });

    // Fetch created profile
    final profile = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .single();

    return UserModel.fromJson(profile);
  }

  // Login with phone + password
  Future<UserModel> login({
    required String phone,
    required String password,
  }) async {
    final email = _phoneToEmail(phone);

    final response = await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );

    if (response.user == null) {
      throw Exception('رقم الهاتف أو كلمة السر غير صحيحة');
    }

    final userId = response.user!.id;

    // Update online status
    await _client.from('profiles').update({
      'is_online': true,
      'last_seen': DateTime.now().toIso8601String(),
    }).eq('id', userId);

    // Fetch user profile
    final profile = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .single();

    return UserModel.fromJson(profile);
  }

  // Logout
  Future<void> logout() async {
    final userId = _client.auth.currentUser?.id;
    if (userId != null) {
      await _client.from('profiles').update({
        'is_online': false,
        'last_seen': DateTime.now().toIso8601String(),
      }).eq('id', userId);
    }
    await _client.auth.signOut();
  }

  // Get current user
  Future<UserModel?> getCurrentUser() async {
    final authUser = _client.auth.currentUser;
    if (authUser == null) return null;

    try {
      final profile = await _client
          .from('profiles')
          .select()
          .eq('id', authUser.id)
          .single();
      return UserModel.fromJson(profile);
    } catch (_) {
      return null;
    }
  }

  // Check if user is logged in
  bool get isLoggedIn => _client.auth.currentUser != null;

  // Search users by username or phone
  Future<List<UserModel>> searchUsers(String query) async {
    final currentUserId = _client.auth.currentUser?.id;
    if (currentUserId == null) return [];

    final results = await _client
        .from('profiles')
        .select()
        .or('username.ilike.%$query%,phone.ilike.%$query%')
        .neq('id', currentUserId)
        .limit(20);

    return (results as List)
        .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // Update profile
  Future<UserModel> updateProfile({
    required String userId,
    String? username,
    String? bio,
    String? avatarUrl,
  }) async {
    final updates = <String, dynamic>{
      'updated_at': DateTime.now().toIso8601String(),
    };
    if (username != null) updates['username'] = username;
    if (bio != null) updates['bio'] = bio;
    if (avatarUrl != null) updates['avatar_url'] = avatarUrl;

    await _client.from('profiles').update(updates).eq('id', userId);

    final profile = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .single();

    return UserModel.fromJson(profile);
  }

  // Get all users (for new chat)
  Future<List<UserModel>> getAllUsers() async {
    final currentUserId = _client.auth.currentUser?.id;
    if (currentUserId == null) return [];

    final results = await _client
        .from('profiles')
        .select()
        .neq('id', currentUserId)
        .order('username');

    return (results as List)
        .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // Get user by ID
  Future<UserModel?> getUserById(String userId) async {
    try {
      final profile = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();
      return UserModel.fromJson(profile);
    } catch (_) {
      return null;
    }
  }
}
