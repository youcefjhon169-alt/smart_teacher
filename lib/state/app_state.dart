// lib/services/app_state.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HistoryItem {
  final String question;
  final String answer;
  final DateTime timestamp;
  final bool wasImage;
  final String subject;

  HistoryItem({
    required this.question,
    required this.answer,
    required this.timestamp,
    required this.wasImage,
    required this.subject,
  });

  Map<String, dynamic> toJson() => {
        'question': question,
        'answer': answer,
        'timestamp': timestamp.toIso8601String(),
        'wasImage': wasImage,
        'subject': subject,
      };

  factory HistoryItem.fromJson(Map<String, dynamic> json) => HistoryItem(
        question: json['question'],
        answer: json['answer'],
        timestamp: DateTime.parse(json['timestamp']),
        wasImage: json['wasImage'] ?? false,
        subject: json['subject'] ?? 'other',
      );
}

class AppState extends ChangeNotifier {
  Locale _locale = const Locale('ar');
  bool _isProUser = false;
  int _dailyRequestCount = 0;
  static const int _freeLimit = 10;
  List<HistoryItem> _history = [];

  Locale get locale => _locale;
  bool get isProUser => _isProUser;
  int get dailyRequestCount => _dailyRequestCount;
  int get questionsRemaining => _isProUser ? 999 : (_freeLimit - _dailyRequestCount).clamp(0, _freeLimit);
  bool get hasReachedDailyLimit => !_isProUser && _dailyRequestCount >= _freeLimit;
  List<HistoryItem> get history => List.unmodifiable(_history);

  AppState() {
    _loadFromPrefs();
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final langCode = prefs.getString('language') ?? 'ar';
    _locale = Locale(langCode);
    _isProUser = prefs.getBool('isPro') ?? false;

    // Reset daily count if new day
    final lastDate = prefs.getString('lastRequestDate');
    final today = DateTime.now().toIso8601String().substring(0, 10);
    if (lastDate != today) {
      _dailyRequestCount = 0;
      await prefs.setInt('dailyCount', 0);
      await prefs.setString('lastRequestDate', today);
    } else {
      _dailyRequestCount = prefs.getInt('dailyCount') ?? 0;
    }

    notifyListeners();
  }

  void setLanguage(String langCode) async {
    _locale = Locale(langCode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', langCode);
    notifyListeners();
  }

  void setProUser(bool value) async {
    _isProUser = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isPro', value);
    notifyListeners();
  }

  Future<bool> incrementRequestCount() async {
    if (hasReachedDailyLimit) return false;
    _dailyRequestCount++;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('dailyCount', _dailyRequestCount);
    notifyListeners();
    return true;
  }

  void addToHistory(HistoryItem item) {
    _history.insert(0, item);
    if (_history.length > 50) _history.removeLast(); // Keep last 50
    notifyListeners();
  }

  void clearHistory() {
    _history.clear();
    notifyListeners();
  }
}