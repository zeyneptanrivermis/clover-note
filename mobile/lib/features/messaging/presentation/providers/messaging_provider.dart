import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api/dio_client.dart';
import '../../../../core/usecases/usecase.dart';
import '../../data/datasources/messaging_remote_data_source.dart';
import '../../data/repositories/messaging_repository_impl.dart';
import '../../domain/entities/conversation_entity.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/repositories/i_messaging_repository.dart';
import '../../domain/usecases/get_conversations_usecase.dart';
import '../../domain/usecases/get_messages_usecase.dart';
import '../../domain/usecases/send_message_usecase.dart';

// ─── DI ───

final messagingDataSourceProvider = Provider<MessagingRemoteDataSource>((ref) {
  return MessagingRemoteDataSourceImpl(dio: DioClient.instance.dio);
});

final messagingRepositoryProvider = Provider<IMessagingRepository>((ref) {
  return MessagingRepositoryImpl(remoteDataSource: ref.read(messagingDataSourceProvider));
});

final getConversationsUseCaseProvider = Provider((ref) =>
    GetConversationsUseCase(ref.read(messagingRepositoryProvider)));

final getMessagesUseCaseProvider = Provider((ref) =>
    GetMessagesUseCase(ref.read(messagingRepositoryProvider)));

final sendMessageUseCaseProvider = Provider((ref) =>
    SendMessageUseCase(ref.read(messagingRepositoryProvider)));

// ─── State ───

class MessagingState {
  final bool isLoading;
  final bool isSending;
  final List<ConversationEntity> conversations;
  final List<MessageEntity> messages;
  final String? activeConversationId;
  final String? error;

  const MessagingState({
    this.isLoading = false,
    this.isSending = false,
    this.conversations = const [],
    this.messages = const [],
    this.activeConversationId,
    this.error,
  });

  MessagingState copyWith({
    bool? isLoading,
    bool? isSending,
    List<ConversationEntity>? conversations,
    List<MessageEntity>? messages,
    String? activeConversationId,
    String? error,
  }) {
    return MessagingState(
      isLoading: isLoading ?? this.isLoading,
      isSending: isSending ?? this.isSending,
      conversations: conversations ?? this.conversations,
      messages: messages ?? this.messages,
      activeConversationId: activeConversationId ?? this.activeConversationId,
      error: error,
    );
  }

  int get totalUnread => conversations.fold(0, (sum, c) => sum + c.unreadCount);
}

final messagingProvider = StateNotifierProvider<MessagingNotifier, MessagingState>((ref) {
  return MessagingNotifier(
    getConversations: ref.read(getConversationsUseCaseProvider),
    getMessages: ref.read(getMessagesUseCaseProvider),
    sendMessage: ref.read(sendMessageUseCaseProvider),
    repository: ref.read(messagingRepositoryProvider),
  );
});

class MessagingNotifier extends StateNotifier<MessagingState> {
  final GetConversationsUseCase _getConversations;
  final GetMessagesUseCase _getMessages;
  final SendMessageUseCase _sendMessage;
  final IMessagingRepository _repository;

  MessagingNotifier({
    required GetConversationsUseCase getConversations,
    required GetMessagesUseCase getMessages,
    required SendMessageUseCase sendMessage,
    required IMessagingRepository repository,
  })  : _getConversations = getConversations,
        _getMessages = getMessages,
        _sendMessage = sendMessage,
        _repository = repository,
        super(const MessagingState());

  Future<void> fetchConversations() async {
    state = state.copyWith(isLoading: true);
    final result = await _getConversations(NoParams());
    result.fold(
      (f) => state = state.copyWith(isLoading: false, error: f.message),
      (list) => state = state.copyWith(isLoading: false, conversations: list),
    );
  }

  Future<void> fetchMessages(String conversationId) async {
    state = state.copyWith(isLoading: true, activeConversationId: conversationId, messages: []);
    final result = await _getMessages(conversationId);
    result.fold(
      (f) => state = state.copyWith(isLoading: false, error: f.message),
      (list) => state = state.copyWith(isLoading: false, messages: list),
    );
    await _repository.markAsRead(conversationId);
  }

  Future<bool> sendText(String conversationId, String text) async {
    if (text.trim().isEmpty) return false;
    state = state.copyWith(isSending: true);
    final result = await _sendMessage(SendMessageParams(
      conversationId: conversationId,
      text: text.trim(),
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

  Future<bool> sendAttachment({
    required String conversationId,
    required String attachmentType,
    required String attachmentId,
    required String attachmentTitle,
    String? attachmentThumb,
    String? text,
  }) async {
    state = state.copyWith(isSending: true);
    final result = await _sendMessage(SendMessageParams(
      conversationId: conversationId,
      text: text,
      attachmentType: attachmentType,
      attachmentId: attachmentId,
      attachmentTitle: attachmentTitle,
      attachmentThumb: attachmentThumb,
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

  Future<String?> startConversation(String otherUserId) async {
    final result = await _repository.startConversation(otherUserId);
    return result.fold((_) => null, (id) => id);
  }
}
