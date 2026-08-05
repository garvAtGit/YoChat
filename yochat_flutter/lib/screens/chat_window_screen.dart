import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../services/data_service.dart';
import '../theme/app_theme.dart';
import '../widgets/avatar_widget.dart';
import '../services/cache_service.dart';

class ChatWindowScreen extends StatefulWidget {
  final String chatId;
  final String otherUid;
  final String otherHandle;
  final String otherDisplayName;

  const ChatWindowScreen({
    super.key,
    required this.chatId,
    required this.otherUid,
    required this.otherHandle,
    required this.otherDisplayName,
  });

  @override
  State<ChatWindowScreen> createState() => _ChatWindowScreenState();
}

class _ChatWindowScreenState extends State<ChatWindowScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final _dataService = DataService();
  Stream<List<Map<String, dynamic>>>? _messagesStream;
  List<Map<String, dynamic>> _cachedMessages = [];
  final List<Map<String, dynamic>> _optimistic = [];
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _loadCache();
    _messagesStream = _dataService.subscribeToMessages(widget.chatId, limit: 100);
    _msgCtrl.addListener(() {
      setState(() => _hasText = _msgCtrl.text.trim().isNotEmpty);
    });
    _markRead();
  }

  Future<void> _loadCache() async {
    final cached = await CacheService.getCachedMessages(widget.chatId);
    if (mounted && cached.isNotEmpty) {
      setState(() => _cachedMessages = cached.cast<Map<String, dynamic>>());
    }
  }

  void _markRead() {
    final uid = context.read<AuthProvider>().user?.uid;
    if (uid != null) _dataService.markChatAsRead(widget.chatId, uid);
  }

  Future<void> _send() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    final uid = context.read<AuthProvider>().user?.uid;
    if (uid == null) return;

    _msgCtrl.clear();
    final now = DateTime.now();
    setState(() {
      _optimistic.insert(0, {
        'id': 'tmp_',
        'senderId': uid,
        'text': text,
        'createdAt': now,
        'isOptimistic': true,
      });
    });
    _scrollCtrl.animateTo(0, duration: const Duration(milliseconds: 220), curve: Curves.easeOut);

    try {
      await _dataService.sendMessage(widget.chatId, text, uid);
      _markRead();
    } catch (e) {
      debugPrint('Send failed: ');
    }
  }

  String _formatTime(dynamic stamp) {
    if (stamp == null) return '';
    final dt = stamp is DateTime ? stamp : (stamp as dynamic).toDate();
    return DateFormat('h:mm a').format(dt);
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CustomColors>()!;
    return Scaffold(
      backgroundColor: colors.bgPrimary,
      appBar: _buildAppBar(colors),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [colors.accentPrimary.withOpacity(0.16), colors.bgPrimary],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: _messagesStream,
                initialData: _cachedMessages,
                builder: (context, snapshot) {
                  final serverMsgs = snapshot.data ?? [];
                  if (snapshot.connectionState == ConnectionState.active) {
                    CacheService.cacheMessages(widget.chatId, serverMsgs);
                  }
                  final allMsgs = [..._optimistic, ...serverMsgs];
                  return ListView.builder(
                    controller: _scrollCtrl,
                    reverse: true,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    itemCount: allMsgs.length,
                    itemBuilder: (context, index) {
                      final msg = allMsgs[index];
                      final myUid = context.read<AuthProvider>().user?.uid;
                      final isOwn = msg['senderId'] == myUid;
                      return Align(
                        alignment: isOwn ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 5),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            gradient: isOwn
                                ? LinearGradient(colors: [colors.accentPrimary, colors.accentBlue.withOpacity(0.85)])
                                : LinearGradient(colors: [colors.bgCard, colors.bgCard.withOpacity(0.9)]),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 4))],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(msg['text'] ?? '', style: TextStyle(color: isOwn ? Colors.white : colors.textPrimary, fontSize: 15)),
                              const SizedBox(height: 4),
                              Text(_formatTime(msg['createdAt']), style: TextStyle(color: colors.textTimestamp, fontSize: 10)),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            _buildInput(colors),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(CustomColors colors) {
    return AppBar(
      backgroundColor: colors.bgCard,
      elevation: 0,
      title: Row(
        children: [
          AvatarWidget(handle: widget.otherHandle, name: widget.otherDisplayName, size: 36, isOnline: false),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.otherDisplayName, style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w700)),
              Text('@', style: TextStyle(color: colors.textSecondary, fontSize: 12)),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(icon: Icon(Icons.more_horiz, color: colors.textSecondary), onPressed: () {}),
      ],
    );
  }

  Widget _buildInput(CustomColors colors) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      color: colors.bgSecondary,
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(color: colors.bgInput, borderRadius: BorderRadius.circular(24)),
              child: TextField(
                controller: _msgCtrl,
                minLines: 1,
                maxLines: 5,
                decoration: InputDecoration.collapsed(
                  hintText: 'Type your signal...',
                  hintStyle: TextStyle(color: colors.textSecondary),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _hasText ? _send : null,
            child: CircleAvatar(
              radius: 20,
              backgroundColor: _hasText ? colors.accentPrimary : colors.divider,
              child: Icon(Icons.send, color: _hasText ? colors.bgPrimary : colors.textSecondary, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}
