import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/message_model.dart';
import '../models/conversation_model.dart';
import '../models/user_model.dart';
import '../patterns/observer/message_observer.dart';
import '../patterns/mediator/chat_mediator.dart';

class ChatService {
  final SupabaseClient _client = Supabase.instance.client;
  RealtimeChannel? _messageChannel;

  // جلب المحادثات باستخدام الدالة المحسّنة (استعلام واحد)
  Future<List<ConversationModel>> getConversations(String userId) async {
    try {
      final data = await _client.rpc(
        'get_conversations_with_participants',
        params: {'p_user_id': userId},
      );

      return (data as List).map((row) {
        final otherUser = UserModel(
          id: row['other_user_id'] as String,
          username: row['other_username'] as String? ?? 'مستخدم',
          avatarUrl: row['other_avatar_url'] as String?,
          phone: row['other_phone'] as String? ?? '',
          isOnline: row['other_is_online'] as bool? ?? false,
          lastSeen: DateTime.now(),
          createdAt: DateTime.now(),
        );

        return ConversationModel(
          id: row['conversation_id'] as String,
          lastMessage: row['last_message'] as String?,
          lastMessageAt: row['last_message_at'] != null
              ? DateTime.parse(row['last_message_at'] as String)
              : null,
          createdAt: DateTime.parse(row['conv_created_at'] as String),
          updatedAt: DateTime.parse(row['conv_updated_at'] as String),
          participants: [otherUser],
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  // إنشاء أو فتح محادثة
  Future<String> getOrCreateConversation(String otherUserId) async {
    final result = await _client.rpc(
      'get_or_create_conversation',
      params: {'other_user_id': otherUserId},
    );
    return result as String;
  }

  // جلب الرسائل
  Future<List<MessageModel>> getMessages(String conversationId) async {
    final data = await _client
        .from('messages')
        .select()
        .eq('conversation_id', conversationId)
        .order('created_at', ascending: true);

    return (data as List)
        .map((m) => MessageModel.fromJson(m as Map<String, dynamic>))
        .toList();
  }

  // إرسال رسالة (نص / صورة / ملف / صوت)
  Future<MessageModel> sendMessage({
    required String conversationId,
    required String senderId,
    required String content,
    String messageType = 'text',
    String? mediaUrl,
    String? fileName,
    int? fileSize,
  }) async {
    final messageData = <String, dynamic>{
      'conversation_id': conversationId,
      'sender_id': senderId,
      'content': content,
      'message_type': messageType,
      if (mediaUrl != null) 'image_url': mediaUrl,
      if (fileName != null) 'file_name': fileName,
      if (fileSize != null) 'file_size': fileSize,
    };

    final result = await _client
        .from('messages')
        .insert(messageData)
        .select()
        .single();

    final message = MessageModel.fromJson(result);
    ChatMediatorImpl.instance.broadcastToConversation(conversationId, message);
    return message;
  }

  // الاشتراك في الرسائل الفورية
  void subscribeToMessages(String conversationId, Function(MessageModel) onMessage) {
    _messageChannel?.unsubscribe();
    _messageChannel = _client
        .channel('messages:$conversationId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'conversation_id',
            value: conversationId,
          ),
          callback: (payload) {
            final message = MessageModel.fromJson(payload.newRecord);
            MessageNotifier.instance.notifyMessageReceived(message);
            onMessage(message);
          },
        )
        .subscribe();
  }

  void unsubscribeFromMessages() {
    _messageChannel?.unsubscribe();
    _messageChannel = null;
  }

  Future<void> markAsRead(String conversationId, String userId) async {
    await _client
        .from('messages')
        .update({'is_read': true})
        .eq('conversation_id', conversationId)
        .neq('sender_id', userId)
        .eq('is_read', false);
    MessageNotifier.instance.notifyMessageRead(conversationId);
  }

  RealtimeChannel subscribeToConversations(String userId, Function() onUpdate) {
    return _client
        .channel('conversations:$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'conversations',
          callback: (_) => onUpdate(),
        )
        .subscribe();
  }
}
