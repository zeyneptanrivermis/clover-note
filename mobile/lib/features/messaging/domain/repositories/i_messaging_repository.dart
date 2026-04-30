import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/conversation_entity.dart';
import '../entities/message_entity.dart';
import '../entities/message_request_entity.dart';

abstract class IMessagingRepository {
  Future<Either<Failure, List<ConversationEntity>>> getConversations();
  Future<Either<Failure, ConversationEntity>> getConversation(String conversationId);
  Future<Either<Failure, ConversationEntity>> openDirectConversation(String targetUserId);
  Future<Either<Failure, ConversationEntity>> createGroup({
    required String name,
    required List<String> memberUserIds,
    bool isSubscriptionRequired,
  });
  Future<Either<Failure, List<MessageEntity>>> getMessages(String conversationId, {int page = 1});
  Future<Either<Failure, MessageEntity>> sendMessage({
    required String conversationId,
    String? content,
    int type,
    String? sharedReferenceId,
    String? replyToMessageId,
  });
  Future<Either<Failure, MessageEntity>> editMessage(String conversationId, String messageId, String content);
  Future<Either<Failure, bool>> markAsRead(String conversationId);
  Future<Either<Failure, bool>> deleteMessage(String conversationId, String messageId);
  Future<Either<Failure, bool>> addGroupMember(String conversationId, String userId);
  Future<Either<Failure, bool>> removeGroupMember(String conversationId, String userId);
  Future<Either<Failure, bool>> leaveConversation(String conversationId);
  Future<Either<Failure, List<MessageRequestEntity>>> getMessageRequests();
  Future<Either<Failure, bool>> acceptMessageRequest(String requestId);
  Future<Either<Failure, bool>> rejectMessageRequest(String requestId);
}
