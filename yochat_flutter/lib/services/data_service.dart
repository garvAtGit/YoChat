import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DataService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Streams user document
  Stream<Map<String, dynamic>?> getUserData(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((snap) => snap.data());
  }

  // Optimized Search (Ad-hoc) to avoid global subscription at startup
  Future<List<Map<String, dynamic>>> searchUsers(String query) async {
    if (query.isEmpty) return [];
    
    final q = query.toLowerCase();
    final snap = await _db.collection('users')
      .where('searchName', isGreaterThanOrEqualTo: q)
      .where('searchName', isLessThanOrEqualTo: '$q\uf8ff')
      .limit(20)
      .get();
      
    return snap.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
  }

  // Streams active chats for current user
  Stream<List<Map<String, dynamic>>> subscribeToActiveChats(String userId) {
    return _db.collection('chats')
      .where('participants', arrayContains: userId)
      .snapshots()
      .asyncMap((snap) async {
        final rawDocs = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
        // Offload sorting to a background isolate to keep UI thread at 60FPS
        return await compute(_sortChats, rawDocs);
      });
  }

  // Standard Chat Stream: Newest First (Index 0 = Newest)
  Stream<List<Map<String, dynamic>>> subscribeToMessages(String chatId, {int limit = 25}) {
    return _db.collection('chats').doc(chatId).collection('messages')
      .orderBy('createdAt', descending: true)
      .limit(limit)
      .snapshots()
      .map((snap) {
        return snap.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
      });
  }

  // Sends a message
  Future<void> sendMessage(String chatId, String text, String senderId) async {
    final chatRef = _db.collection('chats').doc(chatId);
    
    await chatRef.collection('messages').add({
      'text': text,
      'senderId': senderId,
      'createdAt': FieldValue.serverTimestamp(),
      'readBy': [senderId],
    });
    
    final snap = await chatRef.get();
    final participants = List<String>.from(snap.data()?['participants'] ?? []);
    
    final updates = {
      'lastMessage': text,
      'lastMessageTime': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    // Increment unread count for others
    for (final pId in participants) {
      if (pId != senderId) {
        updates['unreadCount.$pId'] = FieldValue.increment(1);
      }
    }

    await chatRef.update(updates);
  }

  // Delete Chat Functional
  Future<void> deleteChat(String chatId) async {
    // Delete message subcollection first
    final msgs = await _db.collection('chats').doc(chatId).collection('messages').get();
    final batch = _db.batch();
    for (var doc in msgs.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_db.collection('chats').doc(chatId));
    await batch.commit();
  }

  // Report User Functional
  Future<void> reportUser(String reporterId, String reportedId, String reason) async {
    await _db.collection('reports').add({
      'reporterId': reporterId,
      'reportedId': reportedId,
      'reason': reason,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Helpers for presence
  Future<void> updateLastSeen(String uid) async {
    await _db.collection('users').doc(uid).update({
      'lastSeen': FieldValue.serverTimestamp(),
    });
  }

  // Helpers for profile
  Future<void> updateProfile(String uid, String displayName, String bio) async {
    await _db.collection('users').doc(uid).update({
      'displayName': displayName.trim(),
      'bio': bio.trim(),
      'searchName': displayName.trim().toLowerCase(),
    });
  }

  String getChatId(String uid1, String uid2) {
    return uid1.compareTo(uid2) < 0 ? '${uid1}_$uid2' : '${uid2}_$uid1';
  }

  Future<void> initializeChat(String chatId, Map<String, dynamic> user1, Map<String, dynamic> user2) async {
    final chatRef = _db.collection('chats').doc(chatId);
    final snap = await chatRef.get();
    if (!snap.exists) {
      await chatRef.set({
        'participants': [user1['uid'], user2['uid']],
        'participantDetails': {
          user1['uid']: {
            'username': user1['username'] ?? '?',
            'displayName': user1['displayName'] ?? 'User',
            'searchName': (user1['displayName'] ?? user1['username'] ?? '?').toString().toLowerCase(),
          },
          user2['uid']: {
            'username': user2['username'] ?? '?',
            'displayName': user2['displayName'] ?? 'User',
            'searchName': (user2['displayName'] ?? user2['username'] ?? '?').toString().toLowerCase(),
          }
        },
        'updatedAt': FieldValue.serverTimestamp(),
        'unreadCount': {
          user1['uid']: 0,
          user2['uid']: 0,
        },
      });
    }
  }

  // Mark chat as read
  Future<void> markChatAsRead(String chatId, String userId) async {
    await _db.collection('chats').doc(chatId).update({
      'unreadCount.$userId': 0,
    });
  }

  // Delete message functional
  Future<void> deleteMessage(String chatId, String messageId) async {
    await _db.collection('chats').doc(chatId).collection('messages').doc(messageId).delete();
  }

  // Reports online status
  Future<void> setUserOnline(String uid, bool isOnline) async {
    await _db.collection('users').doc(uid).update({
      'isOnline': isOnline,
      'lastSeen': FieldValue.serverTimestamp(),
    });
  }
}

List<Map<String, dynamic>> _sortChats(List<Map<String, dynamic>> chats) {
  chats.sort((a, b) {
    final aTime = a['updatedAt'] as Timestamp?;
    final bTime = b['updatedAt'] as Timestamp?;
    if (aTime == null) return 1;
    if (bTime == null) return -1;
    return bTime.compareTo(aTime);
  });
  return chats;
}
