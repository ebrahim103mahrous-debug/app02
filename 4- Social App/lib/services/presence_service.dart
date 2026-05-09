import 'package:supabase_flutter/supabase_flutter.dart';

// ============================================================
// PRESENCE SERVICE - Typing Indicator + Online/Offline Status
// ============================================================
class PresenceService {
  static final PresenceService instance = PresenceService._();
  PresenceService._();

  final _client = Supabase.instance.client;
  RealtimeChannel? _typingChannel;
  RealtimeChannel? _presenceChannel;

  // ===== حالة الاتصال =====
  Future<void> setOnline(bool isOnline) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;
    try {
      await _client.from('profiles').update({
        'is_online': isOnline,
        'last_seen': DateTime.now().toIso8601String(),
      }).eq('id', userId);
    } catch (_) {}
  }

  // ===== الاستماع لحالة الاتصال =====
  void listenToUserPresence(
    String userId,
    void Function(bool isOnline, DateTime? lastSeen) onChanged,
  ) {
    _presenceChannel?.unsubscribe();
    _presenceChannel = _client
        .channel('presence_user:$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'profiles',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'id',
            value: userId,
          ),
          callback: (payload) {
            final data = payload.newRecord;
            final isOnline = data['is_online'] as bool? ?? false;
            final lastSeen = data['last_seen'] != null
                ? DateTime.tryParse(data['last_seen'] as String)
                : null;
            onChanged(isOnline, lastSeen);
          },
        )
        .subscribe();
  }

  void stopListeningToPresence() {
    _presenceChannel?.unsubscribe();
    _presenceChannel = null;
  }

  // ===== إرسال حالة الكتابة =====
  Future<void> setTyping(String conversationId, bool isTyping) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;
    try {
      await _client.from('typing_indicators').upsert({
        'conversation_id': conversationId,
        'user_id': userId,
        'is_typing': isTyping,
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (_) {}
  }

  // ===== الاستماع لحالة الكتابة =====
  void listenToTyping(
    String conversationId,
    String otherUserId,
    void Function(bool isTyping) onChanged,
  ) {
    _typingChannel?.unsubscribe();
    _typingChannel = _client
        .channel('typing:$conversationId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'typing_indicators',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'conversation_id',
            value: conversationId,
          ),
          callback: (payload) {
            final data = payload.newRecord;
            if (data['user_id'] == otherUserId) {
              onChanged(data['is_typing'] as bool? ?? false);
            }
          },
        )
        .subscribe();
  }

  void stopListeningToTyping() {
    _typingChannel?.unsubscribe();
    _typingChannel = null;
  }
}
