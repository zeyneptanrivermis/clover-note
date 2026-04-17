import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/notification_controller.dart';

final notificationControllerProvider = ChangeNotifierProvider<NotificationController>((ref) {
  final controller = NotificationController();
  controller.loadNotifications();
  return controller;
});
