import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/message_model.dart';
import '../models/conversation_model.dart';
import '../services/chat_service.dart';

class ChatProvider extends ChangeNotifier {
  final ChatService _chatService = ChatService();

  List<ConversationModel> _conversations = [];
  List<MessageModel> _messages = [];
  String? _activeConversationId;
  bool _isLoading = false;
  bool _isSending = false;
  String? _errorMessage;
  RealtimeChannel? _conversationChannel;

  List<ConversationModel> get conversations => _conversations;
  List<MessageModel> get messages => _messages;
  String? get activeConversationId => _activeConversationId;
  bool get isLoading => _isLoading;
  bool get isSending => _isSending;
  String? get errorMessage => _errorMessage;

  Future<void> loadConversations(String userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _conversations = await _chatService.getConversations(userId);
    } catch (_) {
      _errorMessage = 'فشل تحميل المحادثات';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> openConversation(String conversationId) async {
    _activeConversationId = conversationId;
    _messages = [];
    _isLoading = true;
    notifyListeners();
    try {
      _messages = await _chatService.getMessages(conversationId);
      _chatService.subscribeToMessages(conversationId, (message) {
        if (!_messages.any((m) => m.id == message.id)) {
          _messages.add(message);
          notifyListeners();
        }
      });
    } catch (_) {
      _errorMessage = 'فشل تحميل الرسائل';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void closeConversation() {
    _chatService.unsubscribeFromMessages();
    _activeConversationId = null;
    _messages = [];
    notifyListeners();
  }

  // إرسال رسالة (نص / ملف / صوت / صورة)
  Future<bool> sendMessage({
    required String conversationId,
    required String senderId,
    required String content,
    String messageType = 'text',
    String? mediaUrl,
    String? fileName,
    int? fileSize,
  }) async {
    _isSending = true;
    notifyListeners();
    try {
      final message = await _chatService.sendMessage(
        conversationId: conversationId,
        senderId: senderId,
        content: content,
        messageType: messageType,
        mediaUrl: mediaUrl,
        fileName: fileName,
        fileSize: fileSize,
      );
      if (!_messages.any((m) => m.id == message.id)) {
        _messages.add(message);
      }
      _updateConversationLastMessage(conversationId, content);
      return true;
    } catch (_) {
      _errorMessage = 'فشل إرسال الرسالة';
      return false;
    } finally {
      _isSending = false;
      notifyListeners();
    }
  }

  Future<String?> getOrCreateConversation(String otherUserId) async {
    try {
      return await _chatService.getOrCreateConversation(otherUserId);
    } catch (_) {
      return null;
    }
  }

  Future<void> markAsRead(String conversationId, String userId) async {
    await _chatService.markAsRead(conversationId, userId);
  }

  void subscribeToConversationUpdates(String userId) {
    _conversationChannel = _chatService.subscribeToConversations(
      userId, () => loadConversations(userId));
  }

  void unsubscribeFromConversations() {
    _conversationChannel?.unsubscribe();
    _conversationChannel = null;
  }

  void _updateConversationLastMessage(String conversationId, String content) {
    final index = _conversations.indexWhere((c) => c.id == conversationId);
    if (index != -1) {
      final updated = _conversations[index].copyWith(
        lastMessage: content, lastMessageAt: DateTime.now(), updatedAt: DateTime.now());
      _conversations[index] = updated;
      _conversations.sort((a, b) {
        final aTime = a.lastMessageAt ?? a.updatedAt;
        final bTime = b.lastMessageAt ?? b.updatedAt;
        return bTime.compareTo(aTime);
      });
      notifyListeners();
    }
  }

  void clearError() { _errorMessage = null; notifyListeners(); }

  @override
  void dispose() {
    _chatService.unsubscribeFromMessages();
    _conversationChannel?.unsubscribe();
    super.dispose();
  }
}
