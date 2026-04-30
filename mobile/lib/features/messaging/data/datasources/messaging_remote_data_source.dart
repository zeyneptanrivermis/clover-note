import 'package:dio/dio.dart';
import '../../../../core/network/network.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';
import '../models/message_request_model.dart';

abstract class MessagingRemoteDataSource {
  Future<List<ConversationModel>> getConversations();
  Future<ConversationModel> getConversation(String conversationId);
  Future<ConversationModel> openDirectConversation(String targetUserId);
  Future<ConversationModel> createGroup({
    required String name,
    required List<String> memberUserIds,
    bool isSubscriptionRequired,
  });
  Future<List<MessageModel>> getMessages(String conversationId, {int page = 1});
  Future<MessageModel> sendMessage({
    required String conversationId,
    String? content,
    int type,
    String? sharedReferenceId,
    String? replyToMessageId,
  });
  Future<MessageModel> editMessage(String conversationId, String messageId, String content);
  Future<bool> markAsRead(String conversationId);
  Future<bool> deleteMessage(String conversationId, String messageId);
  Future<bool> addGroupMember(String conversationId, String userId);
  Future<bool> removeGroupMember(String conversationId, String userId);
  Future<bool> leaveConversation(String conversationId);
  Future<List<MessageRequestModel>> getMessageRequests();
  Future<bool> acceptMessageRequest(String requestId);
  Future<bool> rejectMessageRequest(String requestId);
}

class MessagingRemoteDataSourceImpl implements MessagingRemoteDataSource {
  final Dio _dio;
  MessagingRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  dynamic _unwrap(Response response) {
    final d = response.data;
    if (d is Map && d.containsKey('data')) return d['data'];
    return d;
  }

  @override
  Future<List<ConversationModel>> getConversations() async {
    final response = await _dio.get(ApiEndpoints.conversations);
    final data = _unwrap(response) as List? ?? [];
    return data.map((e) => ConversationModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<ConversationModel> getConversation(String conversationId) async {
    final response = await _dio.get(ApiEndpoints.conversationById(conversationId));
    return ConversationModel.fromJson(_unwrap(response) as Map<String, dynamic>);
  }

  @override
  Future<ConversationModel> openDirectConversation(String targetUserId) async {
    final response = await _dio.post(ApiEndpoints.openDirectConversation(targetUserId));
    return ConversationModel.fromJson(_unwrap(response) as Map<String, dynamic>);
  }

  @override
  Future<ConversationModel> createGroup({
    required String name,
    required List<String> memberUserIds,
    bool isSubscriptionRequired = false,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.createGroup,
      data: {
        'name': name,
        'isSubscriptionRequired': isSubscriptionRequired,
        'memberUserIds': memberUserIds,
      },
    );
    return ConversationModel.fromJson(_unwrap(response) as Map<String, dynamic>);
  }

  @override
  Future<List<MessageModel>> getMessages(String conversationId, {int page = 1}) async {
    final response = await _dio.get(
      ApiEndpoints.conversationMessages(conversationId),
      queryParameters: {'page': page, 'pageSize': 30},
    );
    final data = _unwrap(response) as List? ?? [];
    return data.map((e) => MessageModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<MessageModel> sendMessage({
    required String conversationId,
    String? content,
    int type = 1,
    String? sharedReferenceId,
    String? replyToMessageId,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.sendMessage(conversationId),
      data: {
        if (content != null) 'content': content,
        'type': type,
        if (sharedReferenceId != null) 'sharedReferenceId': sharedReferenceId,
        if (replyToMessageId != null) 'replyToMessageId': replyToMessageId,
      },
    );
    return MessageModel.fromJson(_unwrap(response) as Map<String, dynamic>);
  }

  @override
  Future<MessageModel> editMessage(String conversationId, String messageId, String content) async {
    final response = await _dio.put(
      ApiEndpoints.editMessage(conversationId, messageId),
      data: {'content': content},
    );
    return MessageModel.fromJson(_unwrap(response) as Map<String, dynamic>);
  }

  @override
  Future<bool> markAsRead(String conversationId) async {
    final response = await _dio.put(ApiEndpoints.markConversationRead(conversationId));
    return response.statusCode == 200;
  }

  @override
  Future<bool> deleteMessage(String conversationId, String messageId) async {
    final response = await _dio.delete(ApiEndpoints.deleteMessage(conversationId, messageId));
    return response.statusCode == 200;
  }

  @override
  Future<bool> addGroupMember(String conversationId, String userId) async {
    final response = await _dio.post(ApiEndpoints.addGroupMember(conversationId, userId));
    return response.statusCode == 200;
  }

  @override
  Future<bool> removeGroupMember(String conversationId, String userId) async {
    final response = await _dio.delete(ApiEndpoints.removeGroupMember(conversationId, userId));
    return response.statusCode == 200;
  }

  @override
  Future<bool> leaveConversation(String conversationId) async {
    final response = await _dio.delete(ApiEndpoints.leaveConversation(conversationId));
    return response.statusCode == 200;
  }

  @override
  Future<List<MessageRequestModel>> getMessageRequests() async {
    final response = await _dio.get(ApiEndpoints.messageRequests);
    final data = _unwrap(response) as List? ?? [];
    return data.map((e) => MessageRequestModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<bool> acceptMessageRequest(String requestId) async {
    final response = await _dio.put(ApiEndpoints.acceptMessageRequest(requestId));
    return response.statusCode == 200;
  }

  @override
  Future<bool> rejectMessageRequest(String requestId) async {
    final response = await _dio.put(ApiEndpoints.rejectMessageRequest(requestId));
    return response.statusCode == 200;
  }
}
