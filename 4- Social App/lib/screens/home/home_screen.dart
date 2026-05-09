import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../models/user_model.dart';
import '../../models/conversation_model.dart';
import '../../core/theme.dart';
import '../../services/presence_service.dart';
import '../../widgets/conversation_tile.dart';
import '../../widgets/user_avatar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final _searchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _showSearch = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
      PresenceService.instance.setOnline(true);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        PresenceService.instance.setOnline(true);
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
      case AppLifecycleState.inactive:
        PresenceService.instance.setOnline(false);
        break;
      default:
        break;
    }
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    final auth = context.read<AuthProvider>();
    final chat = context.read<ChatProvider>();
    final userId = auth.currentUser?.id;
    if (userId != null) {
      await chat.loadConversations(userId);
      if (mounted) chat.subscribeToConversationUpdates(userId);
    }
  }

  void _openNewChat() async {
    final auth = context.read<AuthProvider>();
    final users = await auth.getAllUsers();
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.bgSecondary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      isScrollControlled: true,
      builder: (ctx) => _NewChatSheet(users: users),
    );
  }

  Future<void> _startChat(UserModel user) async {
    final chat = context.read<ChatProvider>();
    final auth = context.read<AuthProvider>();
    final convId = await chat.getOrCreateConversation(user.id);
    if (!mounted) return;
    setState(() => _showSearch = false);
    auth.clearSearch();
    if (convId != null) {
      context.push('/chat/$convId', extra: {
        'username': user.username,
        'avatarUrl': user.avatarUrl,
        'userId': user.id,
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    PresenceService.instance.setOnline(false);
    _searchController.dispose();
    context.read<ChatProvider>().unsubscribeFromConversations();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final chat = context.watch<ChatProvider>();
    final currentUser = auth.currentUser;

    return Scaffold(
      key: _scaffoldKey,
      drawer: _buildDrawer(context, currentUser),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => _scaffoldKey.currentState?.openDrawer(),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.bgCard,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: const Icon(Icons.menu_rounded, color: AppTheme.textPrimary),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'شات لايت',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primaryLight,
                            ),
                          ),
                          Text(
                            'مرحباً بك، ${currentUser?.username ?? ''}',
                            style: const TextStyle(
                                fontSize: 13, color: AppTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() => _showSearch = !_showSearch),
                      icon: Icon(
                        _showSearch ? Icons.close_rounded : Icons.search_rounded,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              // Search bar
              if (_showSearch)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (q) => auth.searchUsers(q),
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: 'ابحث عن مستخدم...',
                      prefixIcon: const Icon(Icons.search, color: AppTheme.textMuted),
                      filled: true,
                      fillColor: AppTheme.bgCard,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                  ),
                ),

              // Search results
              if (_showSearch && auth.searchResults.isNotEmpty)
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  decoration: BoxDecoration(
                    color: AppTheme.bgCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: auth.searchResults.length,
                    separatorBuilder: (_, __) => const Divider(height: 1, color: AppTheme.divider),
                    itemBuilder: (context, index) {
                      final user = auth.searchResults[index];
                      return ListTile(
                        leading: UserAvatar(
                          avatarUrl: user.avatarUrl,
                          initials: user.initials,
                          radius: 20,
                        ),
                        title: Text(user.username,
                            style: const TextStyle(
                                color: AppTheme.textPrimary, fontWeight: FontWeight.w500)),
                        subtitle: Text(user.phone,
                            style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                        onTap: () => _startChat(user),
                      );
                    },
                  ),
                ),

              const SizedBox(height: 16),

              // Conversations list
              Expanded(
                child: chat.isLoading
                    ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
                    : chat.conversations.isEmpty
                        ? _buildEmptyState()
                        : RefreshIndicator(
                            onRefresh: _loadData,
                            color: AppTheme.primary,
                            child: GridView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16).copyWith(bottom: 100),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 0.85,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              ),
                              itemCount: chat.conversations.length,
                              itemBuilder: (context, index) {
                                final conv = chat.conversations[index];
                                final other = conv.getOtherParticipant(currentUser?.id ?? '');
                                return _buildGridTile(context, conv, other, currentUser?.id ?? '');
                              },
                            ),
                          ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openNewChat,
        backgroundColor: AppTheme.primary,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: const Icon(Icons.add_comment_rounded, color: Colors.white, size: 28),
      ),
    );
  }

  Widget _buildGridTile(BuildContext context, ConversationModel conv, UserModel? otherUser, String currentUserId) {
    if (otherUser == null) return const SizedBox.shrink();
    final lastTime = conv.lastMessageAt ?? conv.updatedAt;
    final hasMessage = conv.lastMessage != null;

    return InkWell(
      onTap: () {
        context.push('/chat/${conv.id}', extra: {
          'username': otherUser.username,
          'avatarUrl': otherUser.avatarUrl,
          'userId': otherUser.id,
        });
      },
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppTheme.border, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              children: [
                UserAvatar(
                  avatarUrl: otherUser.avatarUrl,
                  initials: otherUser.initials,
                  radius: 32,
                  isOnline: otherUser.isOnline,
                ),
                if (hasMessage) 
                  Positioned(
                    right: 0, top: 0,
                    child: Container(
                      width: 14, height: 14,
                      decoration: BoxDecoration(
                        color: AppTheme.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.bgCard, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              otherUser.username,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              hasMessage ? conv.lastMessage! : 'ابدأ المحادثة...',
              style: TextStyle(
                color: hasMessage ? AppTheme.textSecondary : AppTheme.textMuted,
                fontSize: 12,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, UserModel? currentUser) {
    return Drawer(
      child: Container(
        color: AppTheme.bgSecondary,
        child: SafeArea(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppTheme.border)),
                ),
                child: Row(
                  children: [
                    UserAvatar(
                      avatarUrl: currentUser?.avatarUrl,
                      initials: currentUser?.initials ?? 'U',
                      radius: 30,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            currentUser?.username ?? 'مستخدم',
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            currentUser?.phone ?? '',
                            style: const TextStyle(
                              color: AppTheme.primaryLight,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  children: [
                    _drawerItem(
                      icon: Icons.person_outline,
                      title: 'الملف الشخصي',
                      onTap: () {
                        Navigator.pop(context);
                        context.push('/profile');
                      },
                    ),
                    _drawerItem(
                      icon: Icons.settings_outlined,
                      title: 'الإعدادات',
                      onTap: () {
                        Navigator.pop(context);
                      },
                    ),
                    _drawerItem(
                      icon: Icons.help_outline,
                      title: 'المساعدة والدعم',
                      onTap: () {
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              ),
              const Divider(color: AppTheme.border, height: 1),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.read<AuthProvider>().logout();
                  },
                  icon: const Icon(Icons.logout_rounded, size: 20),
                  label: const Text('تسجيل الخروج'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.error.withValues(alpha: 0.1),
                    foregroundColor: AppTheme.error,
                    elevation: 0,
                    shadowColor: Colors.transparent,
                    side: BorderSide(color: AppTheme.error.withValues(alpha: 0.5)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _drawerItem({required IconData icon, required String title, required VoidCallback onTap}) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primaryLight),
      title: Text(title, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600)),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.chat_bubble_outline_rounded, size: 40, color: AppTheme.primary),
          ),
          const SizedBox(height: 16),
          const Text('لا توجد محادثات بعد',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 16)),
          const SizedBox(height: 8),
          const Text('ابدأ محادثة جديدة الآن',
              style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
        ],
      ),
    );
  }
}

// ============================================================
// NEW CHAT BOTTOM SHEET
// ============================================================
class _NewChatSheet extends StatelessWidget {
  final List<UserModel> users;
  const _NewChatSheet({required this.users});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: AppTheme.border, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 20),
          const Text('محادثة جديدة',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
          const SizedBox(height: 16),
          if (users.isEmpty)
            const Expanded(child: Center(
              child: Text('لا يوجد مستخدمون آخرون', style: TextStyle(color: AppTheme.textMuted)),
            ))
          else
            Expanded(
              child: ListView.builder(
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final user = users[index];
                  return ListTile(
                    leading: UserAvatar(
                      avatarUrl: user.avatarUrl,
                      initials: user.initials,
                      radius: 22,
                      isOnline: user.isOnline,
                    ),
                    title: Text(user.username,
                        style: const TextStyle(
                            color: AppTheme.textPrimary, fontWeight: FontWeight.w500)),
                    subtitle: Text(user.phone,
                        style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                    onTap: () async {
                      final chat = context.read<ChatProvider>();
                      final convId = await chat.getOrCreateConversation(user.id);
                      if (!context.mounted) return;
                      Navigator.pop(context);
                      if (convId != null) {
                        context.push('/chat/$convId', extra: {
                          'username': user.username,
                          'avatarUrl': user.avatarUrl,
                          'userId': user.id,
                        });
                      }
                    },
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
