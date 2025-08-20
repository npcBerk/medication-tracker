import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefsStorage {
  static const String appStateKey = 'stockCounterApp';
  static const String lastStockUpdateKey = 'lastStockUpdate';

  Future<Map<String, dynamic>?> readAppState() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? jsonStr = prefs.getString(appStateKey);
    if (jsonStr == null || jsonStr.isEmpty) return null;
    try {
      return json.decode(jsonStr) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> writeAppState(Map<String, dynamic> map) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(appStateKey, json.encode(map));
  }

  Future<String?> readLastStockUpdate() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(lastStockUpdateKey);
  }

  Future<void> writeLastStockUpdate(String dateString) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(lastStockUpdateKey, dateString);
  }
}
