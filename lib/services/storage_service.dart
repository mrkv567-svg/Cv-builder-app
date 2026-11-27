import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cv_data.dart';

class StorageService {
  static const String _cvKey = 'saved_cv_data_v1';
  static const String _templateKey = 'saved_cv_template_v1';
  static const String _colorKey = 'saved_cv_color_v1';

  Future<CvData> loadCvData() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_cvKey);
    if (raw == null || raw.isEmpty) {
      return CvData.sample();
    }
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return CvData.fromJson(decoded);
    } catch (_) {
      return CvData.sample();
    }
  }

  Future<void> saveCvData(CvData data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cvKey, jsonEncode(data.toJson()));
  }

  Future<String> loadTemplate() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_templateKey) ?? 'classic';
  }

  Future<void> saveTemplate(String template) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_templateKey, template);
  }

  Future<int> loadAccentColor() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_colorKey) ?? 0xFF1E3A8A;
  }

  Future<void> saveAccentColor(int argb) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_colorKey, argb);
  }
}
