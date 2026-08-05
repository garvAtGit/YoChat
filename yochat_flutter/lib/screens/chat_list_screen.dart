import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/data_service.dart';
import '../theme/app_theme.dart';
import '../widgets/avatar_widget.dart';
import 'chat_window_screen.dart';
import 'own_profile_screen.dart';
import '../services/cache_service.dart';
import 'package:intl/intl.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final _dataService = DataService();
  final _searchController = TextEditingController();
  bool _isSearchExpanded = false;
  String _searchQuery = '';
  Timer? _searchTimer;
  Stream<List<Map<String, dynamic>>>? _activeChatsStream;
  String? _currentUid;
  List<Map<String, dynamic>> _searchResults = [];
  bool _isSearchingUsers = false;
  int _currentTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _updatePresence();
  }

  void _updatePresence() {
    final uid = context.read<AuthProvider>().user?.uid;
    if (uid != null) _dataService.updateLastSeen(uid);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final uid = context.read<AuthProvider>().user?.uid;
    if (uid != _currentUid && uid != null) {
      _currentUid = uid;
      _activeChatsStream = _dataService.subscribeToActiveChats(uid);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchTimer?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    setState(() => _searchQuery = query.toLowerCase());
    _searchTimer?.cancel();
    if (query.isEmpty) {
      setState(() => _searchResults = []);
      return;
    }
    _searchTimer = Timer(const Duration(milliseconds: 300), () async {
      setState(() => _isSearchingUsers = true);
      final results = await _dataService.searchUsers(query);
      if (mounted) setState(() { _searchResults = results; _isSearchingUsers = false; });
    });
  }

  String _formatTimestamp(DateTime? date) {
    if (date == null) return '';
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) return DateFormat('h:mm a').format(date);
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return DateFormat('EEEE').format(date);
    return DateFormat('dd/MM/yy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CustomColors>()!;
    final auth = context.watch<AuthProvider>();
    final uid = auth.user?.uid ?? '';
    final userData = auth.userData;

    if (auth.isLoading || uid.isEmpty || _activeChatsStream == null) {
      return Scaffold(
        backgroundColor: colors.bgPrimary,
        body: Center(child: CircularProgressIndicator(color: colors.accentPrimary)),
      );
    }

    return Scaffold(
      backgroundColor: colors.bgPrimary,
      extendBodyBehindAppBar: true,
      appBar: _currentTabIndex == 0 ? _buildAppBar(context, colors) : null,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colors.accentPrimary.withOpacity(0.15),
              colors.bgPrimary,
            ],
          ),
        ),
        child: IndexedStack(
          index: _currentTabIndex,
          children: [
            _isSearchExpanded && _searchQuery.isNotEmpty
                ? _buildSearchResults(context, colors, uid, userData ?? {})
                : _buildChatList(context, colors, uid, userData ?? {}),
            _currentTabIndex == 1 ? OwnProfileScreen(userData: userData ?? {}) : const SizedBox.shrink(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(context, colors),
      floatingActionButton: _currentTabIndex == 0
          ? FloatingActionButton(
              backgroundColor: colors.accentPrimary,
              onPressed: () => setState(() => _isSearchExpanded = true),
              child: Icon(Icons.search, color: colors.bgPrimary),
            )
          : null,
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, CustomColors colors) {
    return AppBar(
      backgroundColor: colors.bgPrimary,
      elevation: 0,
      title: Text(
        'YoChat',
        style: TextStyle(
          color: colors.accentPrimary,
          fontSize: 24,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: InkWell(
            onTap: () => setState(() => _isSearchExpanded = !_isSearchExpanded),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _isSearchExpanded ? colors.accentPrimary : colors.accentBlue,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _isSearchExpanded ? Icons.close : Icons.search,
                color: _isSearchExpanded ? colors.bgPrimary : Colors.white,
                size: 20,
              ),
            ),
          ),
        ),
      ],
      bottom: _isSearchExpanded
          ? PreferredSize(
              preferredSize: const Size.fromHeight(60),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: colors.bgInput,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: colors.accentPrimary, width: 1.5),
                  ),
                  child: TextField(
                    autofocus: true,
                    style: TextStyle(color: colors.textPrimary, fontSize: 15),
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      hintText: 'Search conversations...',
                      hintStyle: TextStyle(color: colors.textSecondary),
                      border: InputBorder.none,
                      icon: Icon(Icons.search, color: colors.textSecondary, size: 20),
                    ),
                  ),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildChatList(BuildContext context, CustomColors colors, String myUid, Map<String, dynamic> myData) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _activeChatsStream,
      initialData: CacheService.getCachedChats(),
      builder: (context, snapshot) {
        final chats = snapshot.data ?? [];
        if (chats.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.chat_bubble_outline, size: 64, color: colors.textSecondary.withOpacity(0.5)),
                const SizedBox(height: 16),
                Text('No conversations yet', style: TextStyle(color: colors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600)),
                Text('Start a new chat to begin', style: TextStyle(color: colors.textSecondary, fontSize: 14)),
              ],
            ),
          );
        }
        return ListView.builder(
          itemCount: chats.length,
          itemBuilder: (context, i) {
            final chat = chats[i];
            return Slidable(
              key: ValueKey(chat['id']),
              endActionPane: ActionPane(
                motion: const ScrollMotion(),
                children: [
                  SlidableAction(
                    onPressed: (_) => _dataService.deleteChat(chat['id']),
                    backgroundColor: colors.accentDanger,
                    foregroundColor: Colors.white,
                    icon: Icons.delete,
                    label: 'Delete',
                  ),
                ],
              ),
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: colors.bgCard,
                  border: Border.all(color: colors.divider.withOpacity(0.4)),
                  boxShadow: [BoxShadow(color: colors.accentPrimary.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: _buildChatTile(context, colors, chat, myUid),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildChatTile(BuildContext context, CustomColors colors, dynamic chat, String currentUserId) {
    final otherUid = (chat['participants'] as List).firstWhere((p) => p != currentUserId);
    final details = chat['participantDetails']?[otherUid];
    final name = details?['displayName'] ?? 'User';
    final handle = details?['username'] ?? 'user';
    final unread = chat['unreadCount']?[currentUserId] ?? 0;
    
    // Dynamic online status
    return StreamBuilder<Map<String, dynamic>?>(
      stream: _dataService.getUserData(otherUid),
      builder: (context, snapshot) {
        final isOnline = snapshot.data?['isOnline'] ?? false;
        
        return InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatWindowScreen(
            chatId: chat['id'],
            otherUid: otherUid,
            otherDisplayName: name,
            otherHandle: handle,
          ))),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: colors.divider, width: 0.5)),
            ),
            child: Row(
              children: [
                AvatarWidget(handle: handle, name: name, size: 50, isOnline: isOnline),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(name, style: TextStyle(color: colors.textPrimary, fontSize: 15, fontWeight: FontWeight.w600)),
                          Text(
                            _formatTimestamp(chat['lastMessageTime']?.toDate()),
                            style: TextStyle(color: colors.textTimestamp, fontSize: 11),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              chat['lastMessage'] ?? 'No messages yet',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: colors.textSecondary, fontSize: 13),
                            ),
                          ),
                          if (unread > 0)
                            Container(
                              margin: const EdgeInsets.only(left: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: colors.unreadBadge,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                unread > 99 ? '99+' : unread.toString(),
                                style: TextStyle(color: colors.bgPrimary, fontSize: 11, fontWeight: FontWeight.w700),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSearchResults(BuildContext context, CustomColors colors, String myUid, Map<String, dynamic> myData) {
    if (_isSearchingUsers) return Center(child: CircularProgressIndicator(color: colors.accentPrimary));
    if (_searchResults.isEmpty) return Center(child: Text('No users found', style: TextStyle(color: colors.textSecondary)));

    return ListView.separated(
      itemCount: _searchResults.length,
      separatorBuilder: (_, __) => Divider(height: 1, color: colors.divider, indent: 76),
      itemBuilder: (context, i) {
        final u = _searchResults[i];
        if (u['uid'] == myUid) return const SizedBox.shrink();
        final username = u['username'] ?? 'User';
        final displayName = u['displayName']?.isNotEmpty == true ? u['displayName'] : username;

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: AvatarWidget(handle: username, name: displayName, size: 48),
          title: Text(displayName, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: colors.textPrimary)),
          subtitle: Text('@$username', style: TextStyle(fontSize: 13, color: colors.textSecondary)),
          onTap: () async {
            final chatId = _dataService.getChatId(myUid, u['uid']);
            await _dataService.initializeChat(chatId, myData, u);
            if (!mounted) return;
            Navigator.push(context, MaterialPageRoute(builder: (_) => ChatWindowScreen(
              chatId: chatId,
              otherUid: u['uid'],
              otherHandle: username,
              otherDisplayName: displayName,
            )));
          },
        );
      },
    );
  }

  Widget _buildBottomNav(BuildContext context, CustomColors colors) {
    return Container(
      decoration: BoxDecoration(
        color: colors.bgSecondary,
        border: Border(top: BorderSide(color: colors.divider, width: 0.5)),
      ),
      child: BottomNavigationBar(
        currentIndex: _currentTabIndex,
        onTap: (i) => setState(() => _currentTabIndex = i),
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedItemColor: colors.accentPrimary,
        unselectedItemColor: colors.textSecondary,
        selectedLabelStyle: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 0.8),
        unselectedLabelStyle: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 0.8),
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: _buildNavIcon(Icons.chat_bubble_outline, false, colors),
            activeIcon: _buildNavIcon(Icons.chat_bubble, true, colors),
            label: 'CHATS',
          ),
          BottomNavigationBarItem(
            icon: _buildNavIcon(Icons.person_outline, false, colors),
            activeIcon: _buildNavIcon(Icons.person, true, colors),
            label: 'PROFILE',
          ),
        ],
      ),
    );
  }

  Widget _buildNavIcon(IconData icon, bool isActive, CustomColors colors) {
    return Container(
      width: 44,
      height: 32,
      decoration: BoxDecoration(
        color: isActive ? colors.accentBlue : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: isActive ? Colors.white : colors.textSecondary, size: 20),
    );
  }
}