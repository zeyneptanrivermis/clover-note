import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:mobile/core/network/api/api_endpoints.dart';
import 'package:mobile/core/network/api/dio_client.dart';
import 'package:mobile/core/models/activity_model.dart';
import 'package:mobile/core/theme/app_colors.dart';

/// Backend'den gelen ham aktivite kaydı
class _RawActivity {
  final String type;
  final String title;
  final DateTime createdAt;

  _RawActivity({required this.type, required this.title, required this.createdAt});

  factory _RawActivity.fromJson(Map<String, dynamic> j) => _RawActivity(
        type: j['type'] as String,
        title: j['title'] as String,
        createdAt: DateTime.parse(j['createdAt'] as String),
      );
}

ActivityModel _toActivityModel(_RawActivity raw) {
  switch (raw.type) {
    case 'NoteAdded':
      return ActivityModel(
        iconCode: Icons.description_rounded.codePoint,
        iconColorValue: AppColors.lightPrimary.value,
        bgColorValue: const Color(0xFFEEF2FF).value,
        title: 'Not paylaşıldı',
        subtitle: '"${raw.title}"',
        time: _timeAgo(raw.createdAt),
      );
    case 'RepositoryCreated':
      return ActivityModel(
        iconCode: Icons.folder_rounded.codePoint,
        iconColorValue: const Color(0xFF059669).value,
        bgColorValue: const Color(0xFFECFDF5).value,
        title: 'Depo oluşturuldu',
        subtitle: '"${raw.title}"',
        time: _timeAgo(raw.createdAt),
      );
    case 'PostCreated':
      return ActivityModel(
        iconCode: Icons.campaign_rounded.codePoint,
        iconColorValue: const Color(0xFFD97706).value,
        bgColorValue: const Color(0xFFFFFBEB).value,
        title: 'Gönderi paylaşıldı',
        subtitle: '"${raw.title}"',
        time: _timeAgo(raw.createdAt),
      );
    default:
      return ActivityModel(
        iconCode: Icons.star_rounded.codePoint,
        iconColorValue: AppColors.lightPrimary.value,
        bgColorValue: const Color(0xFFEEF2FF).value,
        title: raw.type,
        subtitle: raw.title,
        time: _timeAgo(raw.createdAt),
      );
  }
}

String _timeAgo(DateTime date) {
  final diff = DateTime.now().difference(date);
  if (diff.inMinutes < 60) return '${diff.inMinutes} dk önce';
  if (diff.inHours < 24) return '${diff.inHours} sa önce';
  if (diff.inDays < 30) return '${diff.inDays} gün önce';
  if (diff.inDays < 365) return '${(diff.inDays / 30).floor()} ay önce';
  return '${(diff.inDays / 365).floor()} yıl önce';
}

Future<List<ActivityModel>> _fetchActivities(String endpoint) async {
  try {
    final response = await DioClient.instance.dio.get(endpoint);
    final raw = response.data;
    List<dynamic> items;
    if (raw is Map && raw['data'] != null) {
      items = raw['data'] as List<dynamic>;
    } else if (raw is List) {
      items = raw;
    } else {
      return [];
    }
    return items
        .whereType<Map<String, dynamic>>()
        .map((j) => _toActivityModel(_RawActivity.fromJson(j)))
        .toList();
  } catch (_) {
    return [];
  }
}

/// Oturum açmış kullanıcının kendi aktiviteleri
final myActivityProvider = FutureProvider.autoDispose<List<ActivityModel>>((ref) async {
  return _fetchActivities(ApiEndpoints.activityRecent);
});

/// Başka bir kullanıcının aktiviteleri (profil sayfası için)
final userActivityProvider =
    FutureProvider.autoDispose.family<List<ActivityModel>, String>((ref, userId) async {
  return _fetchActivities(ApiEndpoints.userActivity(userId));
});
