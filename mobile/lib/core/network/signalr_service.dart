import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:signalr_netcore/signalr_client.dart';
import 'package:mobile/core/network/api_endpoints.dart';
import 'package:mobile/core/network/dio_client.dart';

/// Singleton SignalR bağlantı yöneticisi.
/// Login sonrası connect(), logout'ta disconnect() çağrılır.
class SignalRService {
  SignalRService._();
  static final SignalRService _instance = SignalRService._();
  static SignalRService get instance => _instance;

  HubConnection? _hubConnection;
  bool _isConnected = false;
  bool get isConnected => _isConnected;

  // Event stream controllers
  final _notificationController = StreamController<Map<String, dynamic>>.broadcast();
  final _followStatusController = StreamController<Map<String, dynamic>>.broadcast();
  final _unreadCountController = StreamController<int>.broadcast();

  Stream<Map<String, dynamic>> get onNotification => _notificationController.stream;
  Stream<Map<String, dynamic>> get onFollowStatusChanged => _followStatusController.stream;
  Stream<int> get onUnreadCountUpdated => _unreadCountController.stream;

  Future<void> connect() async {
    if (_isConnected) return;

    try {
      final token = await DioClient.instance.storage.read(key: 'access_token');
      if (token == null || token.isEmpty) {
        debugPrint('[SignalR] No token found, skipping connection');
        return;
      }

      final hubUrl = '${ApiEndpoints.serverUrl}/hubs/notification';

      _hubConnection = HubConnectionBuilder()
          .withUrl(
            hubUrl,
            options: HttpConnectionOptions(
              accessTokenFactory: () async => token,
              skipNegotiation: true,
              transport: HttpTransportType.WebSockets,
            ),
          )
          .withAutomaticReconnect()
          .build();

      // Event handlers
      _hubConnection!.on('ReceiveNotification', _onReceiveNotification);
      _hubConnection!.on('FollowStatusChanged', _onFollowStatusChanged);
      _hubConnection!.on('UnreadCountUpdated', _onUnreadCountUpdated);

      // Connection state handlers
      _hubConnection!.onclose(({error}) {
        _isConnected = false;
        debugPrint('[SignalR] Connection closed: $error');
      });

      _hubConnection!.onreconnecting(({error}) {
        _isConnected = false;
        debugPrint('[SignalR] Reconnecting: $error');
      });

      _hubConnection!.onreconnected(({connectionId}) {
        _isConnected = true;
        debugPrint('[SignalR] Reconnected: $connectionId');
      });

      await _hubConnection!.start();
      _isConnected = true;
      debugPrint('[SignalR] Connected successfully');
    } catch (e) {
      _isConnected = false;
      debugPrint('[SignalR] Connection error: $e');
    }
  }

  Future<void> disconnect() async {
    if (_hubConnection != null) {
      await _hubConnection!.stop();
      _hubConnection = null;
      _isConnected = false;
      debugPrint('[SignalR] Disconnected');
    }
  }

  void _onReceiveNotification(List<Object?>? args) {
    if (args != null && args.isNotEmpty && args[0] is Map) {
      final data = Map<String, dynamic>.from(args[0] as Map);
      _notificationController.add(data);
      debugPrint('[SignalR] Notification received: ${data['title']}');
    }
  }

  void _onFollowStatusChanged(List<Object?>? args) {
    if (args != null && args.isNotEmpty && args[0] is Map) {
      final data = Map<String, dynamic>.from(args[0] as Map);
      _followStatusController.add(data);
      debugPrint('[SignalR] Follow status changed: $data');
    }
  }

  void _onUnreadCountUpdated(List<Object?>? args) {
    if (args != null && args.isNotEmpty) {
      final count = args[0] as int? ?? 0;
      _unreadCountController.add(count);
      debugPrint('[SignalR] Unread count updated: $count');
    }
  }

  void dispose() {
    _notificationController.close();
    _followStatusController.close();
    _unreadCountController.close();
  }
}
