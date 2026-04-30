import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import '../network/network.dart';
import '../../shared/ui/widgets/top_notification.dart';
import '../../features/navigation/presentation/pages/main_wrapper.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/notes/presentation/pages/note_detail_page.dart';
import '../../features/messaging/presentation/pages/chat_page.dart';

class PushNotificationService {
  static final PushNotificationService instance = PushNotificationService._internal();
  PushNotificationService._internal();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  bool _isInitialized = false;

  Future<void> initialize(BuildContext context) async {
    if (_isInitialized) return;

    // Request permissions (especially for iOS)
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('User granted permission');
      
      // Get the token
      String? token = await _fcm.getToken();
      if (token != null) {
        print('FCM Token: $token');
        await registerToken(token);
      }

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print('Got a message whilst in the foreground!');
        if (message.notification != null) {
          _showForegroundNotification(context, message);
        }
      });

      _isInitialized = true;
    }
  }

  Future<void> registerToken(String token) async {
    try {
      final dio = DioClient.instance.dio;
      await dio.post('/api/notification/register', data: {
        'token': token,
        'tags': ['flutter', Platform.isAndroid ? 'android' : 'ios']
      });
      print('Device registered to backend successfully');
    } catch (e) {
      print('Error registering device token: $e');
    }
  }

  void _showForegroundNotification(BuildContext context, RemoteMessage message) {
    final notification = message.notification!;
    final data = message.data;
    
    TopNotification.show(
      context: context,
      title: notification.title ?? 'Bildirim',
      message: notification.body ?? '',
      onTap: () {
        final referenceType = data['referenceType']?.toString();
        final referenceId = data['referenceId']?.toString();
        final displayName = data['actorName']?.toString() ?? notification.title ?? 'Sohbet';
        
        if (referenceId != null && referenceId.isNotEmpty) {
          if (referenceType == 'Note') {
             MainWrapper.globalKey.currentState?.pushPage(
              NoteDetailPage(noteId: referenceId),
              title: 'Not Detayı',
            );
            return;
          } else if (referenceType == 'Conversation' || referenceType == 'Message') {
            MainWrapper.globalKey.currentState?.pushPage(
              ChatPage(conversationId: referenceId, displayName: displayName),
              title: 'Mesajlar',
            );
            return;
          }
        }

        MainWrapper.globalKey.currentState?.pushPage(
          const NotificationsPage(isSubPage: true),
          title: 'Bildirimler',
        );
      },
    );
  }
}
