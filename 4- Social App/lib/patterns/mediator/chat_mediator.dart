import '../../models/message_model.dart';
import '../observer/message_observer.dart';

// ============================================================
// MEDIATOR PATTERN - لتنظيم التواصل بين المستخدمين
// يمنع التواصل المباشر ويوجّه كل رسالة عبر وسيط مركزي
// ============================================================

// Abstract Colleague - كل مستخدم في النظام
abstract class ChatColleague {
  final String userId;
  ChatColleague({required this.userId});

  void sendMessage(String content, String conversationId);
  void receiveMessage(MessageModel message);
}

// Abstract Mediator - واجهة الوسيط
abstract class ChatMediator {
  void registerColleague(ChatColleague colleague);
  void unregisterColleague(String userId);
  void relayMessage(ChatColleague sender, MessageModel message);
  void broadcastToConversation(String conversationId, MessageModel message);
}

// Concrete Mediator - الوسيط المركزي
class ChatMediatorImpl implements ChatMediator {
  // Singleton
  static final ChatMediatorImpl _instance = ChatMediatorImpl._internal();
  static ChatMediatorImpl get instance => _instance;
  ChatMediatorImpl._internal();

  // Map of userId -> colleague
  final Map<String, ChatColleague> _colleagues = {};

  @override
  void registerColleague(ChatColleague colleague) {
    _colleagues[colleague.userId] = colleague;
  }

  @override
  void unregisterColleague(String userId) {
    _colleagues.remove(userId);
  }

  @override
  void relayMessage(ChatColleague sender, MessageModel message) {
    // Notify the Observer system about the new message
    MessageNotifier.instance.notifyMessageReceived(message);
  }

  @override
  void broadcastToConversation(String conversationId, MessageModel message) {
    // Notify all observers watching this conversation
    MessageNotifier.instance.notifyMessageReceived(message);
  }

  // Dispatch an incoming message to the correct recipient
  void dispatchMessage(MessageModel message, String recipientId) {
    final recipient = _colleagues[recipientId];
    recipient?.receiveMessage(message);

    // Also notify via Observer
    MessageNotifier.instance.notifyMessageReceived(message);
  }

  int get activeColleagueCount => _colleagues.length;
}

// Concrete Colleague - implementation for a chat user
class ChatUser extends ChatColleague {
  final ChatMediator _mediator;

  ChatUser({required super.userId, required ChatMediator mediator})
      : _mediator = mediator;

  @override
  void sendMessage(String content, String conversationId) {
    final message = MessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      conversationId: conversationId,
      senderId: userId,
      content: content,
      createdAt: DateTime.now(),
    );
    _mediator.relayMessage(this, message);
  }

  @override
  void receiveMessage(MessageModel message) {
    // Handle incoming message - UI updates via Observer
  }
}
