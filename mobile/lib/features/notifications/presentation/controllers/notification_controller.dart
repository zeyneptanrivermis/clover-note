import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:mobile/core/services/services.dart';
import 'package:mobile/features/notifications/data/models/notification_model.dart';
import 'package:mobile/features/notifications/data/repositories/notification_repository.dart';

enum NotificationLoadStatus { initial, loading, success, error }

class NotificationState {
  final NotificationLoadStatus status;
  final List<NotificationModel> notifications;
  final int unreadCount;
  final String? errorMessage;
  final String selectedFilter;

  const NotificationState({
    this.status = NotificationLoadStatus.initial,
    this.notifications = const [],
    this.unreadCount = 0,
    this.errorMessage,
    this.selectedFilter = 'Tümü',
  });

  NotificationState copyWith({
    NotificationLoadStatus? status,
    List<NotificationModel>? notifications,
    int? unreadCount,
    String? errorMessage,
    String? selectedFilter,
  }) {
    return NotificationState(
      status: status ?? this.status,
      notifications: notifications ?? this.notifications,
      unreadCount: unreadCount ?? this.unreadCount,
      errorMessage: errorMessage ?? this.errorMessage,
      selectedFilter: selectedFilter ?? this.selectedFilter,
    );
  }

  List<NotificationModel> get filteredNotifications {
    if (selectedFilter == 'Tümü') return notifications;
    if (selectedFilter == 'Sosyal') {
      return notifications.where((n) => n.type == 'follow' || n.type == 'follow_request' || n.type == 'like').toList();
    }
    if (selectedFilter == 'Akademik') {
      return notifications.where((n) => n.type == 'academic' || n.type == 'exam').toList();
    }
    if (selectedFilter == 'Davetler') {
      return notifications.where((n) =>
        n.type == 'invite' ||
        n.type == 'RepositoryInvitation' ||
        n.type == 'NoteShared'
      ).toList();
    }
    return notifications;
  }

  List<NotificationModel> get unreadNotifications =>
      filteredNotifications.where((n) => !n.isRead).toList();

  List<NotificationModel> get readNotifications =>
      filteredNotifications.where((n) => n.isRead).toList();
}

class NotificationController extends ChangeNotifier {
  final NotificationRepository _repository;
  StreamSubscription? _notificationSub;
  StreamSubscription? _unreadCountSub;

  NotificationController({NotificationRepository? repository})
      : _repository = repository ?? NotificationRepository() {
    _listenToSignalR();
  }

  NotificationState _state = const NotificationState();
  NotificationState get state => _state;

  void _listenToSignalR() {
    _notificationSub = SignalRService.instance.onNotification.listen((data) {
      if (data['type']?.toString() == 'direct_message') return;
      final newNotification = NotificationModel.fromJson(data);
      _state = _state.copyWith(
        notifications: [newNotification, ..._state.notifications],
        unreadCount: _state.unreadCount + 1,
      );
      notifyListeners();
    });

    _unreadCountSub = SignalRService.instance.onUnreadCountUpdated.listen((count) {
      _state = _state.copyWith(unreadCount: count);
      notifyListeners();
    });
  }

  Future<void> loadNotifications() async {
    _state = _state.copyWith(status: NotificationLoadStatus.loading);
    notifyListeners();

    try {
      final notifications = (await _repository.getNotifications())
          .where((n) => n.type != 'direct_message')
          .toList();
      final unreadCount = await _repository.getUnreadCount();

      _state = _state.copyWith(
        status: NotificationLoadStatus.success,
        notifications: notifications,
        unreadCount: unreadCount,
      );
    } catch (e) {
      _state = _state.copyWith(
        status: NotificationLoadStatus.error,
        errorMessage: e.toString(),
      );
    }
    notifyListeners();
  }

  void setFilter(String filter) {
    _state = _state.copyWith(selectedFilter: filter);
    notifyListeners();
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await _repository.markAsRead(notificationId);
      final updated = _state.notifications.map((n) {
        if (n.id == notificationId) {
          return NotificationModel(
            id: n.id,
            type: n.type,
            title: n.title,
            message: n.message,
            actorName: n.actorName,
            actorAvatarUrl: n.actorAvatarUrl,
            actorId: n.actorId,
            referenceType: n.referenceType,
            referenceId: n.referenceId,
            isRead: true,
            createdAt: n.createdAt,
            timeAgo: n.timeAgo,
          );
        }
        return n;
      }).toList();
      _state = _state.copyWith(
        notifications: updated,
        unreadCount: (_state.unreadCount - 1).clamp(0, 999),
      );
      notifyListeners();
    } catch (e) {
      debugPrint('Error marking notification as read: $e');
    }
  }

  Future<bool> acceptFollowRequest(String actorId, String notificationId) async {
    final ok = await _repository.acceptFollowRequest(actorId);
    if (ok) {
      final updated = _state.notifications.map((n) {
        if (n.id == notificationId) {
          return NotificationModel(
            id: n.id,
            type: 'follow_request_accepted',
            title: '${n.actorName} takibini kabul ettiniz',
            message: n.message,
            actorName: n.actorName,
            actorAvatarUrl: n.actorAvatarUrl,
            actorId: n.actorId,
            referenceType: n.referenceType,
            referenceId: n.referenceId,
            isRead: true,
            createdAt: n.createdAt,
            timeAgo: n.timeAgo,
          );
        }
        return n;
      }).toList();
      _state = _state.copyWith(notifications: updated);
      notifyListeners();
    }
    return ok;
  }

  Future<bool> rejectFollowRequest(String actorId, String notificationId) async {
    final ok = await _repository.rejectFollowRequest(actorId);
    if (ok) {
      final updated = _state.notifications.map((n) {
        if (n.id == notificationId) {
          return NotificationModel(
            id: n.id,
            type: 'follow_request_rejected',
            title: '${n.actorName} takibini reddettiniz',
            message: n.message,
            actorName: n.actorName,
            actorAvatarUrl: n.actorAvatarUrl,
            actorId: n.actorId,
            referenceType: n.referenceType,
            referenceId: n.referenceId,
            isRead: true,
            createdAt: n.createdAt,
            timeAgo: n.timeAgo,
          );
        }
        return n;
      }).toList();
      _state = _state.copyWith(notifications: updated);
      notifyListeners();
    }
    return ok;
  }

  Future<void> markAllAsRead() async {
    try {
      await _repository.markAllAsRead();
      final updated = _state.notifications.map((n) {
        return NotificationModel(
          id: n.id,
          type: n.type,
          title: n.title,
          message: n.message,
          actorName: n.actorName,
          actorAvatarUrl: n.actorAvatarUrl,
          actorId: n.actorId,
          referenceType: n.referenceType,
          referenceId: n.referenceId,
          isRead: true,
          createdAt: n.createdAt,
          timeAgo: n.timeAgo,
        );
      }).toList();
      _state = _state.copyWith(notifications: updated, unreadCount: 0);
      notifyListeners();
    } catch (e) {
      debugPrint('Error marking all as read: $e');
    }
  }

  @override
  void dispose() {
    _notificationSub?.cancel();
    _unreadCountSub?.cancel();
    super.dispose();
  }
}








