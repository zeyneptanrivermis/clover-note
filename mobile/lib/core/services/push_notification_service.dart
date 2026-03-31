import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import '../network/dio_client.dart';
import '../network/api_endpoints.dart';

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
          _showForegroundNotification(context, message.notification!);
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

  void _showForegroundNotification(BuildContext context, RemoteNotification notification) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              notification.title ?? 'Bildirim',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(notification.body ?? ''),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'Tamam',
          onPressed: () {},
        ),
      ),
    );
  }
}
