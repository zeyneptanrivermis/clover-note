import 'package:dio/dio.dart';
import 'package:mobile/core/network/network.dart';
import 'package:mobile/features/notifications/data/models/notification_model.dart';

class NotificationRepository {
  final Dio _dio;

  NotificationRepository() : _dio = DioClient.instance.dio;

  Future<List<NotificationModel>> getNotifications({int page = 1, int pageSize = 20}) async {
    final response = await _dio.get(
      ApiEndpoints.notifications,
      queryParameters: {'page': page, 'pageSize': pageSize},
    );
    final json = response.data as Map<String, dynamic>;

    if (json.containsKey('data') && json['data'] != null) {
      final data = json['data'];
      if (data is Map<String, dynamic> && data.containsKey('items')) {
        final items = data['items'] as List;
        return items.map((e) => NotificationModel.fromJson(e as Map<String, dynamic>)).toList();
      }
    }
    return [];
  }

  Future<void> markAsRead(String notificationId) async {
    await _dio.put(ApiEndpoints.markNotificationRead(notificationId));
  }

  Future<void> markAllAsRead() async {
    await _dio.put(ApiEndpoints.markAllNotificationsRead);
  }

  Future<int> getUnreadCount() async {
    final response = await _dio.get(ApiEndpoints.unreadNotificationCount);
    final json = response.data as Map<String, dynamic>;
    if (json.containsKey('data') && json['data'] != null) {
      return json['data'] as int;
    }
    return 0;
  }

  Future<bool> acceptFollowRequest(String userId) async {
    try {
      final response = await _dio.put(ApiEndpoints.acceptFollowRequest(userId));
      final json = response.data as Map<String, dynamic>?;
      return json?['succeeded'] == true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> rejectFollowRequest(String userId) async {
    try {
      final response = await _dio.delete(ApiEndpoints.rejectFollowRequest(userId));
      final json = response.data as Map<String, dynamic>?;
      return json?['succeeded'] == true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> registerDeviceToken(String token) async {
    try {
      final response = await _dio.post(
        '${ApiEndpoints.notifications}/register',
        data: {'token': token},
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('[NotificationRepository] Error registering device token: $e');
      return false;
    }
  }
}








