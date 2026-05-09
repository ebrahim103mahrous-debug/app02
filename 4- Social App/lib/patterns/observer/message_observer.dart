import '../../models/message_model.dart';

// ============================================================
// OBSERVER PATTERN - للرسائل الفورية
// يسمح للـ screens بالاشتراك في أحداث الرسائل الجديدة
// ============================================================

// Abstract Observer - يجب على كل مشترك تنفيذ هذه الواجهة
abstract class MessageObserver {
  void onMessageReceived(MessageModel message);
  void onMessageRead(String conversationId);
  void onUserTyping(String userId, String conversationId);
}

// Abstract Subject - واجهة الكيان الذي يدير المشتركين
abstract class MessageSubject {
  void addObserver(MessageObserver observer);
  void removeObserver(MessageObserver observer);
  void notifyMessageReceived(MessageModel message);
  void notifyMessageRead(String conversationId);
  void notifyUserTyping(String userId, String conversationId);
}

// Concrete Subject - المنفذ الفعلي لإدارة المشتركين
class MessageNotifier implements MessageSubject {
  // Singleton للـ notifier
  static final MessageNotifier _instance = MessageNotifier._internal();
  static MessageNotifier get instance => _instance;
  MessageNotifier._internal();

  final List<MessageObserver> _observers = [];

  @override
  void addObserver(MessageObserver observer) {
    if (!_observers.contains(observer)) {
      _observers.add(observer);
    }
  }

  @override
  void removeObserver(MessageObserver observer) {
    _observers.remove(observer);
  }

  @override
  void notifyMessageReceived(MessageModel message) {
    for (final observer in List<MessageObserver>.from(_observers)) {
      observer.onMessageReceived(message);
    }
  }

  @override
  void notifyMessageRead(String conversationId) {
    for (final observer in List<MessageObserver>.from(_observers)) {
      observer.onMessageRead(conversationId);
    }
  }

  @override
  void notifyUserTyping(String userId, String conversationId) {
    for (final observer in List<MessageObserver>.from(_observers)) {
      observer.onUserTyping(userId, conversationId);
    }
  }

  int get observerCount => _observers.length;
}
