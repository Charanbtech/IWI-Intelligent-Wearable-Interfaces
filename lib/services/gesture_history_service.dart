import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class HistoryItem {
  final String content;
  final DateTime timestamp;

  HistoryItem(this.content, this.timestamp);

  Map<String, dynamic> toJson() => {
        'content': content,
        'timestamp': timestamp.toIso8601String(),
      };

  factory HistoryItem.fromJson(Map<String, dynamic> json) => HistoryItem(
        json['content'],
        DateTime.parse(json['timestamp']),
      );
}

class GestureHistoryService {
  static const String _key = 'gesture_history';
  static List<HistoryItem> _cache = [];

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_key);
    if (data != null) {
      final List<dynamic> jsonList = jsonDecode(data);
      _cache = jsonList.map((e) => HistoryItem.fromJson(e)).toList();
    }
  }

  static Future<void> add(String gesture) async {
    final item = HistoryItem(gesture, DateTime.now());
    _cache.insert(0, item); // Add to top
    if (_cache.length > 50) _cache.removeLast(); // Limit to 50
    await _save();
  }

  static List<HistoryItem> getHistory() {
    return List.from(_cache);
  }

  static Future<void> clear() async {
    _cache.clear();
    await _save();
  }

  static Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final String data = jsonEncode(_cache.map((e) => e.toJson()).toList());
    await prefs.setString(_key, data);
  }
}
