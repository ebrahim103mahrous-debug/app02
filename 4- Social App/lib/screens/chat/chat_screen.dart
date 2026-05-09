import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:path_provider/path_provider.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../services/storage_service.dart';
import '../../services/presence_service.dart';
import '../../core/theme.dart';
import '../../widgets/message_bubble.dart';
import '../../widgets/user_avatar.dart';

class ChatScreen extends StatefulWidget {
  final String conversationId;
  final String otherUsername;
  final String? otherAvatarUrl;
  final String otherUserId;

  const ChatScreen({
    super.key,
    required this.conversationId,
    required this.otherUsername,
    this.otherAvatarUrl,
    required this.otherUserId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final _storageService = StorageService();
  final _soundRecorder = FlutterSoundRecorder();
  final _presence = PresenceService.instance;

  bool _isSendVisible = false;
  bool _isRecording = false;
  bool _isUploadingMedia = false;
  int _recordingSeconds = 0;
  Timer? _recordingTimer;
  String? _recordingPath;

  // Typing + Presence state
  bool _otherIsTyping = false;
  bool _otherIsOnline = false;
  DateTime? _otherLastSeen;
  Timer? _typingTimer;

  @override
  void initState() {
    super.initState();
    _messageController.addListener(_onTextChanged);
    timeago.setLocaleMessages('ar', timeago.ArMessages());
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadMessages();
      _startPresenceListeners();
    });
  }

  void _onTextChanged() {
    final hasText = _messageController.text.trim().isNotEmpty;
    setState(() => _isSendVisible = hasText);

    if (hasText) {
      _presence.setTyping(widget.conversationId, true);
      _typingTimer?.cancel();
      _typingTimer = Timer(const Duration(seconds: 2), () {
        _presence.setTyping(widget.conversationId, false);
      });
    } else {
      _typingTimer?.cancel();
      _presence.setTyping(widget.conversationId, false);
    }
  }

  void _startPresenceListeners() {
    // حالة الكتابة
    _presence.listenToTyping(
      widget.conversationId,
      widget.otherUserId,
      (isTyping) {
        if (mounted) setState(() => _otherIsTyping = isTyping);
      },
    );

    // حالة الاتصال
    _presence.listenToUserPresence(
      widget.otherUserId,
      (isOnline, lastSeen) {
        if (mounted) {
          setState(() {
            _otherIsOnline = isOnline;
            _otherLastSeen = lastSeen;
          });
        }
      },
    );
  }

  String get _statusText {
    if (_otherIsTyping) return 'يكتب الآن...';
    if (_otherIsOnline) return 'متصل الآن';
    if (_otherLastSeen != null) {
      return 'آخر ظهور ${timeago.format(_otherLastSeen!, locale: 'ar')}';
    }
    return 'غير متصل';
  }

  Color get _statusColor {
    if (_otherIsTyping) return AppTheme.primary;
    if (_otherIsOnline) return AppTheme.success;
    return AppTheme.textMuted;
  }

  Future<void> _loadMessages() async {
    if (!mounted) return;
    final auth = context.read<AuthProvider>();
    final chat = context.read<ChatProvider>();
    await chat.openConversation(widget.conversationId);
    await chat.markAsRead(widget.conversationId, auth.currentUser?.id ?? '');
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendTextMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    // إيقاف مؤشر الكتابة فوراً عند الإرسال
    _typingTimer?.cancel();
    _presence.setTyping(widget.conversationId, false);

    final auth = context.read<AuthProvider>();
    final chat = context.read<ChatProvider>();
    _messageController.clear();
    await chat.sendMessage(
      conversationId: widget.conversationId,
      senderId: auth.currentUser?.id ?? '',
      content: text,
    );
    _scrollToBottom();
  }

  // ===== إرفاق الملفات =====
  Future<void> _pickAndSendFile() async {
    final auth = context.read<AuthProvider>();
    final chat = context.read<ChatProvider>();
    final file = await _storageService.pickFile();
    if (file == null || file.bytes == null) return;

    setState(() => _isUploadingMedia = true);
    try {
      final userId = auth.currentUser?.id ?? '';
      final isImage = _storageService.isImageFile(file.name);
      final contentType = _storageService.getContentType(file.name);
      final url = await _storageService.uploadFileBytes(
          userId, file.bytes!, file.name, contentType: contentType);
      if (!mounted) return;
      await chat.sendMessage(
        conversationId: widget.conversationId,
        senderId: userId,
        content: file.name,
        messageType: isImage ? 'image' : 'file',
        mediaUrl: url,
        fileName: file.name,
        fileSize: file.size,
      );
      _scrollToBottom();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('فشل رفع الملف'), backgroundColor: AppTheme.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploadingMedia = false);
    }
  }

  // ===== تسجيل الصوت =====
  Future<void> _startRecording() async {
    try {
      await _soundRecorder.openRecorder();
      final dir = await getTemporaryDirectory();
      _recordingPath = '${dir.path}/audio_${DateTime.now().millisecondsSinceEpoch}.aac';
      await _soundRecorder.startRecorder(toFile: _recordingPath, codec: Codec.aacADTS);
      _recordingSeconds = 0;
      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _recordingSeconds++);
      });
      setState(() => _isRecording = true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('فشل التسجيل - تحقق من إذن المايكروفون')));
      }
    }
  }

  Future<void> _cancelRecording() async {
    _recordingTimer?.cancel();
    await _soundRecorder.stopRecorder();
    await _soundRecorder.closeRecorder();
    if (_recordingPath != null) {
      final f = File(_recordingPath!);
      if (await f.exists()) await f.delete();
    }
    if (mounted) setState(() { _isRecording = false; _recordingSeconds = 0; });
  }

  Future<void> _stopAndSendRecording() async {
    _recordingTimer?.cancel();
    final duration = _recordingSeconds;
    await _soundRecorder.stopRecorder();
    await _soundRecorder.closeRecorder();
    final path = _recordingPath;
    if (path == null || !mounted) {
      setState(() { _isRecording = false; _recordingSeconds = 0; });
      return;
    }
    setState(() { _isRecording = false; _isUploadingMedia = true; });
    try {
      final auth = context.read<AuthProvider>();
      final chat = context.read<ChatProvider>();
      final userId = auth.currentUser?.id ?? '';
      final bytes = await File(path).readAsBytes();
      final url = await _storageService.uploadFileBytes(
          userId, bytes, 'audio_$duration.aac', contentType: 'audio/aac');
      await File(path).delete();
      if (!mounted) return;
      await chat.sendMessage(
        conversationId: widget.conversationId,
        senderId: userId,
        content: 'رسالة صوتية (${_formatTime(duration)})',
        messageType: 'audio',
        mediaUrl: url,
      );
      _scrollToBottom();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('فشل إرسال الصوت'), backgroundColor: AppTheme.error));
      }
    } finally {
      _recordingSeconds = 0;
      _recordingPath = null;
      if (mounted) setState(() => _isUploadingMedia = false);
    }
  }

  String _formatTime(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    _presence.setTyping(widget.conversationId, false);
    _presence.stopListeningToTyping();
    _presence.stopListeningToPresence();
    _messageController.removeListener(_onTextChanged);
    _messageController.dispose();
    _scrollController.dispose();
    _recordingTimer?.cancel();
    _soundRecorder.closeRecorder();
    context.read<ChatProvider>().closeConversation();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final chat = context.watch<ChatProvider>();
    final currentUserId = auth.currentUser?.id ?? '';
    if (chat.messages.isNotEmpty) _scrollToBottom();

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(child: _buildMessageList(chat, currentUserId)),
          if (_isUploadingMedia) _buildUploadingIndicator(),
          _buildInputArea(chat),
        ],
      ),
    );
  }

  AppBar _buildAppBar() => AppBar(
    backgroundColor: AppTheme.bgSecondary,
    leading: IconButton(
      icon: const Icon(Icons.arrow_back_ios_rounded, color: AppTheme.textPrimary),
      onPressed: () => Navigator.pop(context),
    ),
    title: Row(
      children: [
        Stack(
          children: [
            UserAvatar(
              avatarUrl: widget.otherAvatarUrl,
              initials: widget.otherUsername.isNotEmpty
                  ? widget.otherUsername.substring(0, widget.otherUsername.length >= 2 ? 2 : 1).toUpperCase()
                  : 'U',
              radius: 18,
              isOnline: _otherIsOnline,
            ),
          ],
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.otherUsername,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
              // مؤشر الكتابة / الاتصال
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Text(
                  _statusText,
                  key: ValueKey(_statusText),
                  style: TextStyle(
                    fontSize: 11,
                    color: _statusColor,
                    fontStyle: _otherIsTyping ? FontStyle.italic : FontStyle.normal,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _buildMessageList(ChatProvider chat, String currentUserId) {
    if (chat.isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.primary));
    }
    if (chat.messages.isEmpty) {
      return const Center(
        child: Text('ابدأ المحادثة...', style: TextStyle(color: AppTheme.textMuted, fontSize: 14)),
      );
    }
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: chat.messages.length,
      itemBuilder: (context, index) {
        final message = chat.messages[index];
        bool showTime = index == 0;
        if (index > 0) {
          final diff = message.createdAt.difference(chat.messages[index - 1].createdAt);
          if (diff.inMinutes > 5) showTime = true;
        }
        return MessageBubble(
          message: message,
          isSentByMe: message.senderId == currentUserId,
          showTime: showTime,
        );
      },
    );
  }

  Widget _buildUploadingIndicator() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    color: AppTheme.bgSecondary,
    child: const Row(children: [
      SizedBox(width: 16, height: 16,
          child: CircularProgressIndicator(color: AppTheme.primary, strokeWidth: 2)),
      SizedBox(width: 10),
      Text('جارٍ الرفع...', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
    ]),
  );

  Widget _buildInputArea(ChatProvider chat) => Container(
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
    decoration: const BoxDecoration(
      color: AppTheme.bgSecondary,
      border: Border(top: BorderSide(color: AppTheme.border, width: 0.5)),
    ),
    child: _isRecording ? _buildRecordingBar() : _buildNormalBar(chat),
  );

  Widget _buildRecordingBar() => Row(children: [
    GestureDetector(
      onTap: _cancelRecording,
      child: Container(
        width: 42, height: 42,
        decoration: BoxDecoration(
            color: AppTheme.error.withValues(alpha: 0.15), shape: BoxShape.circle),
        child: const Icon(Icons.delete_outline_rounded, color: AppTheme.error, size: 20),
      ),
    ),
    const SizedBox(width: 12),
    Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppTheme.error.withValues(alpha: 0.5)),
        ),
        child: Row(children: [
          _buildPulsingDot(),
          const SizedBox(width: 10),
          Text('جارٍ التسجيل... ${_formatTime(_recordingSeconds)}',
              style: const TextStyle(
                  color: AppTheme.error, fontSize: 14, fontWeight: FontWeight.w500)),
        ]),
      ),
    ),
    const SizedBox(width: 8),
    GestureDetector(
      onTap: _stopAndSendRecording,
      child: Container(
        width: 48, height: 48,
        decoration: const BoxDecoration(gradient: AppTheme.primaryGradient, shape: BoxShape.circle),
        child: const Icon(Icons.send_rounded, color: Colors.white, size: 22),
      ),
    ),
  ]);

  Widget _buildPulsingDot() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.4, end: 1.0),
      duration: const Duration(milliseconds: 600),
      builder: (_, v, __) => Opacity(
        opacity: v,
        child: Container(width: 10, height: 10,
            decoration: const BoxDecoration(color: AppTheme.error, shape: BoxShape.circle)),
      ),
      onEnd: () => setState(() {}),
    );
  }

  Widget _buildNormalBar(ChatProvider chat) => Row(children: [
    Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(children: [
          const SizedBox(width: 16),
          Expanded(
            child: TextField(
              controller: _messageController,
              maxLines: null,
              decoration: const InputDecoration(
                hintText: 'اكتب رسالة...',
                border: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
              style: const TextStyle(color: AppTheme.textPrimary),
              onSubmitted: (_) => _sendTextMessage(),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.attach_file_rounded, color: AppTheme.textMuted, size: 22),
            onPressed: _isUploadingMedia ? null : _pickAndSendFile,
            tooltip: 'إرفاق ملف',
          ),
        ]),
      ),
    ),
    const SizedBox(width: 8),
    GestureDetector(
      onTap: _isSendVisible ? _sendTextMessage : (_isUploadingMedia ? null : _startRecording),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 48, height: 48,
        decoration: BoxDecoration(
          gradient: !_isUploadingMedia ? AppTheme.primaryGradient : null,
          color: _isUploadingMedia ? AppTheme.bgCard : null,
          shape: BoxShape.circle,
          boxShadow: _isSendVisible
              ? [BoxShadow(color: AppTheme.primary.withValues(alpha: 0.4), blurRadius: 12)]
              : null,
        ),
        child: Icon(
          _isSendVisible ? Icons.send_rounded : Icons.mic_rounded,
          color: _isUploadingMedia ? AppTheme.textMuted : Colors.white,
          size: 22,
        ),
      ),
    ),
  ]);
}
