import 'package:hive_flutter/hive_flutter.dart';

class CacheService {
  static const String chatsBoxName = 'active_chats';
  static const String messagesBoxName = 'chat_messages';
  static const String userBoxName = 'user_metadata';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(chatsBoxName);
    await Hive.openBox(userBoxName);
    // Messages box will be opened per chat ID: 'messages_$chatId'
  }

  // --- Chats caching ---
  static List<Map<String, dynamic>> getCachedChats() {
    final box = Hive.box(chatsBoxName);
    return box.values.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  static Future<void> cacheChats(List<Map<String, dynamic>> chats) async {
    final box = Hive.box(chatsBoxName);
    await box.clear();
    for (var chat in chats) {
      await box.add(chat);
    }
  }

  // --- Messages caching ---
  static Future<List<Map<String, dynamic>>> getCachedMessages(String chatId) async {
    final name = '${messagesBoxName}_$chatId';
    final box = await Hive.openBox(name);
    return box.values.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  static Future<void> cacheMessages(String chatId, List<Map<String, dynamic>> messages) async {
    final name = '${messagesBoxName}_$chatId';
    final box = await Hive.openBox(name);
    await box.clear();
    // Only cache the last 50 for instant cold start
    final toCache = messages.take(50).toList();
    for (var msg in toCache) {
      await box.add(msg);
    }
  }

  // --- User metadata caching ---
  static Map<String, dynamic>? getCachedUser(String uid) {
    final box = Hive.box(userBoxName);
    final data = box.get(uid);
    if (data == null) return null;
    return Map<String, dynamic>.from(data);
  }

  static Future<void> cacheUser(String uid, Map<String, dynamic> data) async {
    final box = Hive.box(userBoxName);
    await box.put(uid, data);
  }

  static Future<void> clearAll() async {
    await Hive.deleteFromDisk();
  }
}
