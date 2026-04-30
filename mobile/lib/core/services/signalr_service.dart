import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:signalr_netcore/signalr_client.dart';
import 'package:mobile/core/network/api/api_endpoints.dart';
import 'package:mobile/core/services/storage_service.dart';

class SignalRService {
  SignalRService._();
  static final SignalRService _instance = SignalRService._();
  static SignalRService get instance => _instance;

  HubConnection? _hubConnection;
  bool _isConnected = false;
  bool get isConnected => _isConnected;

  // Existing streams
  final _notificationController = StreamController<Map<String, dynamic>>.broadcast();
  final _followStatusController = StreamController<Map<String, dynamic>>.broadcast();
  final _unreadCountController = StreamController<int>.broadcast();

  // DM streams
  final _receiveMessageController = StreamController<Map<String, dynamic>>.broadcast();
  final _messageEditedController = StreamController<Map<String, dynamic>>.broadcast();
  final _messageDeletedController = StreamController<Map<String, dynamic>>.broadcast();
  final _messageReadController = StreamController<Map<String, dynamic>>.broadcast();
  final _directUnreadCountController = StreamController<Map<String, dynamic>>.broadcast();
  final _addedToGroupController = StreamController<Map<String, dynamic>>.broadcast();
  final _messageRequestAcceptedController = StreamController<Map<String, dynamic>>.broadcast();
  final _messageRequestRejectedController = StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get onNotification => _notificationController.stream;
  Stream<Map<String, dynamic>> get onFollowStatusChanged => _followStatusController.stream;
  Stream<int> get onUnreadCountUpdated => _unreadCountController.stream;

  Stream<Map<String, dynamic>> get onReceiveMessage => _receiveMessageController.stream;
  Stream<Map<String, dynamic>> get onMessageEdited => _messageEditedController.stream;
  Stream<Map<String, dynamic>> get onMessageDeleted => _messageDeletedController.stream;
  Stream<Map<String, dynamic>> get onMessageRead => _messageReadController.stream;
  Stream<Map<String, dynamic>> get onDirectUnreadCountUpdated => _directUnreadCountController.stream;
  Stream<Map<String, dynamic>> get onAddedToGroup => _addedToGroupController.stream;
  Stream<Map<String, dynamic>> get onMessageRequestAccepted => _messageRequestAcceptedController.stream;
  Stream<Map<String, dynamic>> get onMessageRequestRejected => _messageRequestRejectedController.stream;

  Future<void> connect() async {
    if (_isConnected) return;

    try {
      final token = await StorageService().getAccessToken();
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
            ),
          )
          .withAutomaticReconnect()
          .build();

      // Existing event handlers
      _hubConnection!.on('ReceiveNotification', _onReceiveNotification);
      _hubConnection!.on('FollowStatusChanged', _onFollowStatusChanged);
      _hubConnection!.on('UnreadCountUpdated', _onUnreadCountUpdated);

      // DM event handlers
      _hubConnection!.on('ReceiveMessage', _onReceiveMessage);
      _hubConnection!.on('MessageEdited', _onMessageEdited);
      _hubConnection!.on('MessageDeleted', _onMessageDeleted);
      _hubConnection!.on('MessageRead', _onMessageRead);
      _hubConnection!.on('DirectUnreadCountUpdated', _onDirectUnreadCountUpdated);
      _hubConnection!.on('AddedToGroup', _onAddedToGroup);
      _hubConnection!.on('MessageRequestAccepted', _onMessageRequestAccepted);
      _hubConnection!.on('MessageRequestRejected', _onMessageRequestRejected);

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

  // ── Existing handlers ─────────────────────────────────────────────────

  void _onReceiveNotification(List<Object?>? args) {
    if (args != null && args.isNotEmpty && args[0] is Map) {
      _notificationController.add(Map<String, dynamic>.from(args[0] as Map));
    }
  }

  void _onFollowStatusChanged(List<Object?>? args) {
    if (args != null && args.isNotEmpty && args[0] is Map) {
      _followStatusController.add(Map<String, dynamic>.from(args[0] as Map));
    }
  }

  void _onUnreadCountUpdated(List<Object?>? args) {
    if (args != null && args.isNotEmpty) {
      _unreadCountController.add(args[0] as int? ?? 0);
    }
  }

  // ── DM handlers ───────────────────────────────────────────────────────

  void _onReceiveMessage(List<Object?>? args) {
    if (args != null && args.isNotEmpty && args[0] is Map) {
      _receiveMessageController.add(Map<String, dynamic>.from(args[0] as Map));
      debugPrint('[SignalR] ReceiveMessage');
    }
  }

  void _onMessageDeleted(List<Object?>? args) {
    if (args != null && args.isNotEmpty && args[0] is Map) {
      _messageDeletedController.add(Map<String, dynamic>.from(args[0] as Map));
    }
  }

  void _onMessageEdited(List<Object?>? args) {
    if (args != null && args.isNotEmpty && args[0] is Map) {
      _messageEditedController.add(Map<String, dynamic>.from(args[0] as Map));
    }
  }

  void _onMessageRead(List<Object?>? args) {
    if (args != null && args.isNotEmpty && args[0] is Map) {
      _messageReadController.add(Map<String, dynamic>.from(args[0] as Map));
    }
  }

  void _onDirectUnreadCountUpdated(List<Object?>? args) {
    if (args != null && args.isNotEmpty && args[0] is Map) {
      _directUnreadCountController.add(Map<String, dynamic>.from(args[0] as Map));
    }
  }

  void _onAddedToGroup(List<Object?>? args) {
    if (args != null && args.isNotEmpty && args[0] is Map) {
      _addedToGroupController.add(Map<String, dynamic>.from(args[0] as Map));
    }
  }

  void _onMessageRequestAccepted(List<Object?>? args) {
    if (args != null && args.isNotEmpty && args[0] is Map) {
      _messageRequestAcceptedController.add(Map<String, dynamic>.from(args[0] as Map));
    }
  }

  void _onMessageRequestRejected(List<Object?>? args) {
    if (args != null && args.isNotEmpty && args[0] is Map) {
      _messageRequestRejectedController.add(Map<String, dynamic>.from(args[0] as Map));
    }
  }

  void dispose() {
    _notificationController.close();
    _followStatusController.close();
    _unreadCountController.close();
    _receiveMessageController.close();
    _messageEditedController.close();
    _messageDeletedController.close();
    _messageReadController.close();
    _directUnreadCountController.close();
    _addedToGroupController.close();
    _messageRequestAcceptedController.close();
    _messageRequestRejectedController.close();
  }
}
