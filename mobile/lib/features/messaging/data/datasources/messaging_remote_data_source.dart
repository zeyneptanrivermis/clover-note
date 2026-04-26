import 'package:dio/dio.dart';
import '../../../../core/network/network.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';

abstract class MessagingRemoteDataSource {
  Future<List<ConversationModel>> getConversations();
  Future<List<MessageModel>> getMessages(String conversationId);
  Future<MessageModel> sendMessage({
    required String conversationId,
    String? text,
    String? attachmentType,
    String? attachmentId,
    String? attachmentTitle,
    String? attachmentThumb,
  });
  Future<String> startConversation(String otherUserId);
  Future<bool> markAsRead(String conversationId);
}

class MessagingRemoteDataSourceImpl implements MessagingRemoteDataSource {
  final Dio _dio;
  MessagingRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  @override
  Future<List<ConversationModel>> getConversations() async {
    final response = await _dio.get(ApiEndpoints.conversations);
    if (response.statusCode == 200) {
      final data = response.data is Map ? response.data['data'] ?? [] : response.data;
      return (data as List).map((e) => ConversationModel.fromJson(e)).toList();
    }
    return [];
  }

  @override
  Future<List<MessageModel>> getMessages(String conversationId) async {
    final response = await _dio.get(ApiEndpoints.conversationMessages(conversationId));
    if (response.statusCode == 200) {
      final data = response.data is Map ? response.data['data'] ?? [] : response.data;
      return (data as List).map((e) => MessageModel.fromJson(e)).toList();
    }
    return [];
  }

  @override
  Future<MessageModel> sendMessage({
    required String conversationId,
    String? text,
    String? attachmentType,
    String? attachmentId,
    String? attachmentTitle,
    String? attachmentThumb,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.sendMessage(conversationId),
      data: {
        if (text != null) 'text': text,
        if (attachmentType != null) 'attachmentType': attachmentType,
        if (attachmentId != null) 'attachmentId': attachmentId,
        if (attachmentTitle != null) 'attachmentTitle': attachmentTitle,
        if (attachmentThumb != null) 'attachmentThumb': attachmentThumb,
      },
    );
    final body = response.data is Map && response.data.containsKey('data')
        ? response.data['data']
        : response.data;
    return MessageModel.fromJson(body);
  }

  @override
  Future<String> startConversation(String otherUserId) async {
    final response = await _dio.post(
      ApiEndpoints.conversations,
      data: {'otherUserId': otherUserId},
    );
    final body = response.data is Map && response.data.containsKey('data')
        ? response.data['data']
        : response.data;
    return body['id']?.toString() ?? '';
  }

  @override
  Future<bool> markAsRead(String conversationId) async {
    final response = await _dio.post(ApiEndpoints.markConversationRead(conversationId));
    return response.statusCode == 200;
  }
}
