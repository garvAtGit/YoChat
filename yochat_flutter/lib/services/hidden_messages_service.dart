import 'package:shared_preferences/shared_preferences.dart';

class HiddenMessagesService {
  static const _key = 'hidden_message_ids';
  
  static Future<Set<String>> getHiddenIds() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? [];
    return list.toSet();
  }

  static Future<void> hideMessage(String messageId) async {
    final prefs = await SharedPreferences.getInstance();
    final current = (prefs.getStringList(_key) ?? []).toSet();
    current.add(messageId);
    await prefs.setStringList(_key, current.toList());
  }
}
