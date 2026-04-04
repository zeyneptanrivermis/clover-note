import 'package:flutter/material.dart';
import 'package:mobile/core/models/models.dart';
import 'package:mobile/core/services/storage_service.dart';
import 'package:mobile/core/constants/storage_keys.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'dart:convert';

class ActivityService extends ChangeNotifier {
  // Singleton Pattern
  static final ActivityService _instance = ActivityService._internal();
  factory ActivityService() => _instance;
  ActivityService._internal() {
    _loadActivities();
  }

  final _storage = StorageService();
  
  final List<ActivityModel> _activities = [];

  List<ActivityModel> get activities => _activities;

  Future<void> _loadActivities() async {
    try {
      final jsonStr = await _storage.getActivities();
      if (jsonStr != null) {
        final List<dynamic> decoded = jsonDecode(jsonStr);
        _activities.clear();
        _activities.addAll(decoded.map((m) => ActivityModel.fromMap(m)).toList());
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Aktivite yükleme hatası: $e');
    }
  }

  Future<void> _saveActivities() async {
    try {
      final jsonStr = jsonEncode(_activities.map((a) => a.toMap()).toList());
      await _storage.saveActivities(jsonStr);
    } catch (e) {
      debugPrint('Aktivite kaydetme hatası: $e');
    }
  }

  void addActivity(ActivityModel activity) {
    _activities.insert(0, activity);
    if (_activities.length > 5) {
      _activities.removeLast();
    }
    _saveActivities();
    notifyListeners();
  }

  void addNoteUploadActivity(String title) {
    addActivity(ActivityModel(
      iconCode: Icons.description.codePoint,
      iconColorValue: AppColors.lightPrimary.value,
      bgColorValue: 0xFFEEF2FF,
      title: 'Yeni not paylaşıldı',
      subtitle: '"$title"',
      time: 'Şimdi',
    ));
  }
}








