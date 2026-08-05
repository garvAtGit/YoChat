import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../services/data_service.dart';
import '../theme/app_theme.dart';
import '../widgets/avatar_widget.dart';
import 'chat_window_screen.dart';

class OtherProfileScreen extends StatelessWidget {
  final String uid;

  const OtherProfileScreen({super.key, required this.uid});

  String _formatStatus(dynamic lastSeen) {
    if (lastSeen == null) return 'Offline';
    final DateTime lastSeenDate = (lastSeen as Timestamp).toDate();
    final now = DateTime.now();
    final diff = now.difference(lastSeenDate);

    if (diff.inMinutes < 5) return 'Online';
    
    final timeStr = DateFormat('MMM d, h:mm a').format(lastSeenDate);
    return 'Last seen: $timeStr';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CustomColors>()!;
    final dataService = DataService();

    return Scaffold(
      backgroundColor: colors.bgPrimary,
      appBar: AppBar(
        backgroundColor: colors.bgPrimary,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: StreamBuilder<Map<String, dynamic>?>(
        stream: dataService.getUserData(uid),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return Center(child: CircularProgressIndicator(color: colors.accentBlue));
          
          final data = snapshot.data!;
          final handle = data['username'] ?? 'User';
          final displayName = data['displayName']?.isNotEmpty == true ? data['displayName'] : handle;
          final bio = data['bio']?.isNotEmpty == true ? data['bio'] : 'No bio yet.';
          final status = _formatStatus(data['lastSeen']);
          final bool isOnline = status == 'Online';

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 32),
                Center(child: AvatarWidget(handle: handle, name: displayName, size: 120, isOnline: isOnline)),
                const SizedBox(height: 24),
                Text(displayName, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: colors.textPrimary)),
                Text('@$handle', style: TextStyle(fontSize: 16, color: colors.textSecondary)),
                const SizedBox(height: 8),
                Text(status, style: TextStyle(fontSize: 14, color: isOnline ? colors.accentBlue : colors.textSecondary, fontWeight: isOnline ? FontWeight.w600 : FontWeight.normal)),
                
                const SizedBox(height: 48),
                
                _buildSectionHeader('BIO', colors),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.bgSecondary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(bio, style: TextStyle(fontSize: 16, color: colors.textPrimary, height: 1.5)),
                ),
                
                const SizedBox(height: 64),
                
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () async {
                      final currUser = context.read<AuthProvider>().userData;
                      if (currUser == null) return;
                      final chatId = dataService.getChatId(currUser['uid'], data['uid'] ?? uid);
                      await dataService.initializeChat(chatId, currUser, data);
                      
                      if (context.mounted) {
                        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ChatWindowScreen(
                          chatId: chatId,
                          otherUid: data['uid'] ?? uid,
                          otherHandle: handle,
                          otherDisplayName: displayName,
                        )));
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.accentPrimary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Send Message', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(height: 48),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String label, CustomColors colors) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: colors.textSecondary, letterSpacing: 1)),
    );
  }
}
