import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/conversation_entity.dart';
import '../entities/message_entity.dart';

abstract class IMessagingRepository {
  Future<Either<Failure, List<ConversationEntity>>> getConversations();
  Future<Either<Failure, List<MessageEntity>>> getMessages(String conversationId);
  Future<Either<Failure, MessageEntity>> sendMessage({
    required String conversationId,
    String? text,
    String? attachmentType,
    String? attachmentId,
    String? attachmentTitle,
    String? attachmentThumb,
  });
  Future<Either<Failure, String>> startConversation(String otherUserId);
  Future<Either<Failure, bool>> markAsRead(String conversationId);
}
