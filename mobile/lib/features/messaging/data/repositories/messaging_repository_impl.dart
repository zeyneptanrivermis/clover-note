import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/conversation_entity.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/entities/message_request_entity.dart';
import '../../domain/repositories/i_messaging_repository.dart';
import '../datasources/messaging_remote_data_source.dart';

class MessagingRepositoryImpl implements IMessagingRepository {
  final MessagingRemoteDataSource remoteDataSource;
  MessagingRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<ConversationEntity>>> getConversations() async {
    try {
      return Right(await remoteDataSource.getConversations());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ConversationEntity>> getConversation(String conversationId) async {
    try {
      return Right(await remoteDataSource.getConversation(conversationId));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ConversationEntity>> openDirectConversation(String targetUserId) async {
    try {
      return Right(await remoteDataSource.openDirectConversation(targetUserId));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ConversationEntity>> createGroup({
    required String name,
    required List<String> memberUserIds,
    bool isSubscriptionRequired = false,
  }) async {
    try {
      return Right(await remoteDataSource.createGroup(
        name: name,
        memberUserIds: memberUserIds,
        isSubscriptionRequired: isSubscriptionRequired,
      ));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<MessageEntity>>> getMessages(String conversationId, {int page = 1}) async {
    try {
      return Right(await remoteDataSource.getMessages(conversationId, page: page));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, MessageEntity>> sendMessage({
    required String conversationId,
    String? content,
    int type = 1,
    String? sharedReferenceId,
    String? replyToMessageId,
  }) async {
    try {
      return Right(await remoteDataSource.sendMessage(
        conversationId: conversationId,
        content: content,
        type: type,
        sharedReferenceId: sharedReferenceId,
        replyToMessageId: replyToMessageId,
      ));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, MessageEntity>> editMessage(String conversationId, String messageId, String content) async {
    try {
      return Right(await remoteDataSource.editMessage(conversationId, messageId, content));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> markAsRead(String conversationId) async {
    try {
      return Right(await remoteDataSource.markAsRead(conversationId));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteMessage(String conversationId, String messageId) async {
    try {
      return Right(await remoteDataSource.deleteMessage(conversationId, messageId));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> addGroupMember(String conversationId, String userId) async {
    try {
      return Right(await remoteDataSource.addGroupMember(conversationId, userId));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> removeGroupMember(String conversationId, String userId) async {
    try {
      return Right(await remoteDataSource.removeGroupMember(conversationId, userId));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> leaveConversation(String conversationId) async {
    try {
      return Right(await remoteDataSource.leaveConversation(conversationId));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<MessageRequestEntity>>> getMessageRequests() async {
    try {
      return Right(await remoteDataSource.getMessageRequests());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> acceptMessageRequest(String requestId) async {
    try {
      return Right(await remoteDataSource.acceptMessageRequest(requestId));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> rejectMessageRequest(String requestId) async {
    try {
      return Right(await remoteDataSource.rejectMessageRequest(requestId));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
