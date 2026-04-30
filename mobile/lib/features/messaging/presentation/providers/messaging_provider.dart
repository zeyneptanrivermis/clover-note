import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/network/api/dio_client.dart';
import '../../../../core/services/signalr_service.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/usecases/usecase.dart';
import '../../data/datasources/messaging_remote_data_source.dart';
import '../../data/models/message_model.dart';
import '../../data/repositories/messaging_repository_impl.dart';
import '../../domain/entities/conversation_entity.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/entities/message_request_entity.dart';
import '../../domain/repositories/i_messaging_repository.dart';
import '../../domain/usecases/get_conversations_usecase.dart';
import '../../domain/usecases/get_message_requests_usecase.dart';
import '../../domain/usecases/get_messages_usecase.dart';
import '../../domain/usecases/send_message_usecase.dart';

// ─── DI ──────────────────────────────────────────────────────────────────────

final messagingDataSourceProvider = Provider<MessagingRemoteDataSource>((ref) {
  return MessagingRemoteDataSourceImpl(dio: DioClient.instance.dio);
});

final messagingRepositoryProvider = Provider<IMessagingRepository>((ref) {
  return MessagingRepositoryImpl(remoteDataSource: ref.read(messagingDataSourceProvider));
});

final getConversationsUseCaseProvider = Provider(
    (ref) => GetConversationsUseCase(ref.read(messagingRepositoryProvider)));

final getMessagesUseCaseProvider = Provider(
    (ref) => GetMessagesUseCase(ref.read(messagingRepositoryProvider)));

final sendMessageUseCaseProvider = Provider(
    (ref) => SendMessageUseCase(ref.read(messagingRepositoryProvider)));

final getMessageRequestsUseCaseProvider = Provider(
    (ref) => GetMessageRequestsUseCase(ref.read(messagingRepositoryProvider)));

// ─── State ───────────────────────────────────────────────────────────────────

class MessagingState {
  final bool isLoading;
  final bool isSending;
  final String currentAppUserId;
  final List<ConversationEntity> conversations;
  final List<MessageEntity> messages;
  final String? activeConversationId;
  final List<MessageRequestEntity> messageRequests;
  final MessageEntity? replyingTo;
  final String? error;

  const MessagingState({
    this.isLoading = false,
    this.isSending = false,
    this.currentAppUserId = '',
    this.conversations = const [],
    this.messages = const [],
    this.activeConversationId,
    this.messageRequests = const [],
    this.replyingTo,
    this.error,
  });

  MessagingState copyWith({
    bool? isLoading,
    bool? isSending,
    String? currentAppUserId,
    List<ConversationEntity>? conversations,
    List<MessageEntity>? messages,
    String? activeConversationId,
    List<MessageRequestEntity>? messageRequests,
    MessageEntity? replyingTo,
    bool clearReply = false,
    String? error,
  }) {
    return MessagingState(
      isLoading: isLoading ?? this.isLoading,
      isSending: isSending ?? this.isSending,
      currentAppUserId: currentAppUserId ?? this.currentAppUserId,
      conversations: conversations ?? this.conversations,
      messages: messages ?? this.messages,
      activeConversationId: activeConversationId ?? this.activeConversationId,
      messageRequests: messageRequests ?? this.messageRequests,
      replyingTo: clearReply ? null : (replyingTo ?? this.replyingTo),
      error: error,
    );
  }

  int get totalUnread => conversations.fold(0, (sum, c) => sum + c.unreadCount);
  int get pendingRequestCount => messageRequests.length;
  bool isMe(String senderId) => senderId == currentAppUserId;
}

// ─── Notifier ────────────────────────────────────────────────────────────────

final messagingProvider = StateNotifierProvider<MessagingNotifier, MessagingState>((ref) {
  return MessagingNotifier(
    getConversations: ref.read(getConversationsUseCaseProvider),
    getMessages: ref.read(getMessagesUseCaseProvider),
    sendMessage: ref.read(sendMessageUseCaseProvider),
    getMessageRequests: ref.read(getMessageRequestsUseCaseProvider),
    repository: ref.read(messagingRepositoryProvider),
  );
});

class MessagingNotifier extends StateNotifier<MessagingState> {
  final GetConversationsUseCase _getConversations;
  final GetMessagesUseCase _getMessages;
  final SendMessageUseCase _sendMessage;
  final GetMessageRequestsUseCase _getMessageRequests;
  final IMessagingRepository _repository;

  StreamSubscription? _receiveMessageSub;
  StreamSubscription? _messageEditedSub;
  StreamSubscription? _messageDeletedSub;
  StreamSubscription? _messageReadSub;
  StreamSubscription? _directUnreadSub;
  StreamSubscription? _addedToGroupSub;
  StreamSubscription? _requestAcceptedSub;
  StreamSubscription? _requestRejectedSub;

  MessagingNotifier({
    required GetConversationsUseCase getConversations,
    required GetMessagesUseCase getMessages,
    required SendMessageUseCase sendMessage,
    required GetMessageRequestsUseCase getMessageRequests,
    required IMessagingRepository repository,
  })  : _getConversations = getConversations,
        _getMessages = getMessages,
        _sendMessage = sendMessage,
        _getMessageRequests = getMessageRequests,
        _repository = repository,
        super(const MessagingState()) {
    _init();
  }

  Future<void> _init() async {
    final appUserId = await StorageService().read(StorageKeys.appUserId) ?? '';
    state = state.copyWith(currentAppUserId: appUserId);
    _listenSignalR();
  }

  void _listenSignalR() {
    _receiveMessageSub = SignalRService.instance.onReceiveMessage.listen((data) async {
      final msg = MessageModel.fromSignalR(data);
      if (msg.conversationId == state.activeConversationId) {
        final exists = state.messages.any((m) => m.id == msg.id);
        if (!exists) {
          state = state.copyWith(messages: [...state.messages, msg]);
        }
      }
      // Refresh conversation list to update last message
      fetchConversations();
    });

    _messageDeletedSub = SignalRService.instance.onMessageDeleted.listen((data) {
      final msgId = data['messageId']?.toString() ?? '';
      final updated = state.messages.map((m) {
        if (m.id == msgId) {
          return MessageModel(
            id: m.id,
            conversationId: m.conversationId,
            senderId: m.senderId,
            senderName: m.senderName,
            senderAvatarUrl: m.senderAvatarUrl,
            content: null,
            type: m.type,
            sentAt: m.sentAt,
            isDeleted: true,
            isRead: m.isRead,
          );
        }
        return m;
      }).toList();
      state = state.copyWith(messages: updated);
    });

    _messageEditedSub = SignalRService.instance.onMessageEdited.listen((data) {
      final edited = MessageModel.fromSignalR(data);
      final updated = state.messages.map((m) => m.id == edited.id ? edited : m).toList();
      state = state.copyWith(messages: updated);
      fetchConversations();
    });

    _messageReadSub = SignalRService.instance.onMessageRead.listen((data) {
      final conversationId = data['conversationId']?.toString() ?? '';
      if (conversationId != state.activeConversationId) return;
      final readAt = DateTime.tryParse(data['readAt']?.toString() ?? '');

      final updated = state.messages.map((m) {
        if (m.conversationId == conversationId &&
            m.senderId == state.currentAppUserId &&
            (readAt == null || !m.sentAt.isAfter(readAt))) {
          return MessageModel(
            id: m.id,
            conversationId: m.conversationId,
            senderId: m.senderId,
            senderName: m.senderName,
            senderAvatarUrl: m.senderAvatarUrl,
            content: m.content,
            type: m.type,
            sharedReferenceId: m.sharedReferenceId,
            replyTo: m.replyTo,
            sentAt: m.sentAt,
            editedAt: m.editedAt,
            isDeleted: m.isDeleted,
            isRead: true,
          );
        }
        return m;
      }).toList();

      state = state.copyWith(messages: updated);
    });

    _directUnreadSub = SignalRService.instance.onDirectUnreadCountUpdated.listen((data) {
      final conversationId = data['conversationId']?.toString() ?? '';
      final unreadCount = (data['unreadCount'] as num?)?.toInt() ?? 0;
      final updated = state.conversations.map((c) {
        if (c.id != conversationId) return c;
        return ConversationEntity(
          id: c.id,
          type: c.type,
          name: c.name,
          avatarUrl: c.avatarUrl,
          isSubscriptionRequired: c.isSubscriptionRequired,
          createdAt: c.createdAt,
          lastMessageAt: c.lastMessageAt,
          lastMessage: c.lastMessage,
          unreadCount: unreadCount,
          participants: c.participants,
          requestStatus: c.requestStatus,
        );
      }).toList();

      state = state.copyWith(conversations: updated);
    });

    _addedToGroupSub = SignalRService.instance.onAddedToGroup.listen((_) {
      fetchConversations();
    });

    _requestAcceptedSub = SignalRService.instance.onMessageRequestAccepted.listen((data) {
      final convId = data['conversationId']?.toString() ?? '';
      // Mark the conversation as accepted in local list
      final updated = state.conversations.map((c) {
        if (c.id == convId) {
          return ConversationEntity(
            id: c.id,
            type: c.type,
            name: c.name,
            avatarUrl: c.avatarUrl,
            isSubscriptionRequired: c.isSubscriptionRequired,
            createdAt: c.createdAt,
            lastMessageAt: c.lastMessageAt,
            lastMessage: c.lastMessage,
            unreadCount: c.unreadCount,
            participants: c.participants,
            requestStatus: MessageRequestStatus.accepted,
          );
        }
        return c;
      }).toList();
      state = state.copyWith(conversations: updated);
    });

    _requestRejectedSub = SignalRService.instance.onMessageRequestRejected.listen((data) {
      fetchConversations();
    });
  }

  @override
  void dispose() {
    _receiveMessageSub?.cancel();
    _messageEditedSub?.cancel();
    _messageDeletedSub?.cancel();
    _messageReadSub?.cancel();
    _directUnreadSub?.cancel();
    _addedToGroupSub?.cancel();
    _requestAcceptedSub?.cancel();
    _requestRejectedSub?.cancel();
    super.dispose();
  }

  // ── Conversations ─────────────────────────────────────────────────────

  Future<void> fetchConversations() async {
    state = state.copyWith(isLoading: true);
    final result = await _getConversations(NoParams());
    result.fold(
      (f) => state = state.copyWith(isLoading: false, error: f.message),
      (list) => state = state.copyWith(isLoading: false, conversations: list),
    );
  }

  Future<ConversationEntity?> openDirect(String targetUserId) async {
    final result = await _repository.openDirectConversation(targetUserId);
    return result.fold(
      (failure) {
        debugPrint('openDirect failure: ${failure.message}');
        return null;
      },
      (conv) {
        final exists = state.conversations.any((c) => c.id == conv.id);
        if (!exists) {
          state = state.copyWith(conversations: [conv, ...state.conversations]);
        }
        return conv;
      },
    );
  }

  Future<ConversationEntity?> refreshConversation(String conversationId) async {
    final result = await _repository.getConversation(conversationId);
    return result.fold(
      (failure) {
        state = state.copyWith(error: failure.message);
        return null;
      },
      (conv) {
        final updated = [
          conv,
          ...state.conversations.where((c) => c.id != conversationId),
        ];
        state = state.copyWith(conversations: updated);
        return conv;
      },
    );
  }

  Future<ConversationEntity?> createGroup({
    required String name,
    required List<String> memberUserIds,
    bool isSubscriptionRequired = false,
  }) async {
    final result = await _repository.createGroup(
      name: name,
      memberUserIds: memberUserIds,
      isSubscriptionRequired: isSubscriptionRequired,
    );
    return result.fold(
      (failure) {
        state = state.copyWith(error: failure.message);
        return null;
      },
      (conv) {
        state = state.copyWith(conversations: [conv, ...state.conversations]);
        return conv;
      },
    );
  }

  // ── Messages ──────────────────────────────────────────────────────────

  Future<void> fetchMessages(String conversationId) async {
    state = state.copyWith(
      isLoading: true,
      activeConversationId: conversationId,
      messages: [],
    );
    final result = await _getMessages(conversationId);
    result.fold(
      (f) => state = state.copyWith(isLoading: false, error: f.message),
      (list) => state = state.copyWith(isLoading: false, messages: list),
    );
  }

  Future<void> markConversationRead(String conversationId) async {
    await _repository.markAsRead(conversationId);
    final updated = state.conversations.map((c) {
      if (c.id != conversationId) return c;
      return ConversationEntity(
        id: c.id,
        type: c.type,
        name: c.name,
        avatarUrl: c.avatarUrl,
        isSubscriptionRequired: c.isSubscriptionRequired,
        createdAt: c.createdAt,
        lastMessageAt: c.lastMessageAt,
        lastMessage: c.lastMessage,
        unreadCount: 0,
        participants: c.participants,
        requestStatus: c.requestStatus,
      );
    }).toList();
    state = state.copyWith(conversations: updated);
  }

  void clearActiveConversation(String conversationId) {
    if (state.activeConversationId == conversationId) {
      state = state.copyWith(activeConversationId: '');
    }
  }

  Future<bool> sendText(String conversationId, String text) async {
    if (text.trim().isEmpty) return false;
    state = state.copyWith(isSending: true);
    final result = await _sendMessage(SendMessageParams(
      conversationId: conversationId,
      content: text.trim(),
      replyToMessageId: state.replyingTo?.id,
    ));
    return result.fold(
      (f) {
        state = state.copyWith(isSending: false, error: f.message);
        return false;
      },
      (msg) {
        state = state.copyWith(
          isSending: false,
          messages: [...state.messages, msg],
          clearReply: true,
        );
        return true;
      },
    );
  }

  Future<bool> sendShared({
    required String conversationId,
    required int type, // 2=post, 3=note, 4=repo
    required String referenceId,
    String? caption,
  }) async {
    state = state.copyWith(isSending: true);
    final result = await _sendMessage(SendMessageParams(
      conversationId: conversationId,
      content: caption,
      type: type,
      sharedReferenceId: referenceId,
    ));
    return result.fold(
      (f) {
        state = state.copyWith(isSending: false, error: f.message);
        return false;
      },
      (msg) {
        state = state.copyWith(
          isSending: false,
          messages: [...state.messages, msg],
        );
        return true;
      },
    );
  }

  Future<void> deleteMessage(String conversationId, String messageId) async {
    await _repository.deleteMessage(conversationId, messageId);
    final updated = state.messages.map((m) {
      if (m.id == messageId) {
        return MessageModel(
          id: m.id,
          conversationId: m.conversationId,
          senderId: m.senderId,
          senderName: m.senderName,
          senderAvatarUrl: m.senderAvatarUrl,
          content: null,
          type: m.type,
          sentAt: m.sentAt,
          isDeleted: true,
          isRead: m.isRead,
        );
      }
      return m;
    }).toList();
    state = state.copyWith(messages: updated);
  }

  Future<bool> addGroupMember(String conversationId, String userId) async {
    final result = await _repository.addGroupMember(conversationId, userId);
    return result.fold(
      (failure) {
        state = state.copyWith(error: failure.message);
        return false;
      },
      (_) {
        refreshConversation(conversationId);
        return true;
      },
    );
  }

  Future<bool> removeGroupMember(String conversationId, String userId) async {
    final result = await _repository.removeGroupMember(conversationId, userId);
    return result.fold(
      (failure) {
        state = state.copyWith(error: failure.message);
        return false;
      },
      (_) {
        refreshConversation(conversationId);
        return true;
      },
    );
  }

  Future<bool> leaveConversation(String conversationId) async {
    final result = await _repository.leaveConversation(conversationId);
    return result.fold(
      (failure) {
        state = state.copyWith(error: failure.message);
        return false;
      },
      (_) {
        state = state.copyWith(
          conversations: state.conversations.where((c) => c.id != conversationId).toList(),
          activeConversationId: state.activeConversationId == conversationId ? '' : state.activeConversationId,
        );
        return true;
      },
    );
  }

  Future<bool> editText(String conversationId, String messageId, String text) async {
    if (text.trim().isEmpty) return false;
    final result = await _repository.editMessage(conversationId, messageId, text.trim());
    return result.fold(
      (f) {
        state = state.copyWith(error: f.message);
        return false;
      },
      (edited) {
        final updated = state.messages.map((m) => m.id == edited.id ? edited : m).toList();
        state = state.copyWith(messages: updated);
        fetchConversations();
        return true;
      },
    );
  }

  void setReplyingTo(MessageEntity? message) {
    state = message == null
        ? state.copyWith(clearReply: true)
        : state.copyWith(replyingTo: message);
  }

  // ── Message Requests ─────────────────────────────────────────────────

  Future<void> fetchMessageRequests() async {
    final result = await _getMessageRequests(NoParams());
    result.fold(
      (f) => state = state.copyWith(error: f.message),
      (list) => state = state.copyWith(messageRequests: list),
    );
  }

  Future<bool> acceptRequest(String requestId) async {
    final result = await _repository.acceptMessageRequest(requestId);
    return result.fold((_) => false, (_) {
      final updated = state.messageRequests.where((r) => r.id != requestId).toList();
      state = state.copyWith(messageRequests: updated);
      fetchConversations();
      return true;
    });
  }

  Future<bool> rejectRequest(String requestId) async {
    final result = await _repository.rejectMessageRequest(requestId);
    return result.fold((_) => false, (_) {
      final updated = state.messageRequests.where((r) => r.id != requestId).toList();
      state = state.copyWith(messageRequests: updated);
      return true;
    });
  }
}
