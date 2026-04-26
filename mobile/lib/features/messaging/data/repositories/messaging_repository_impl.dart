import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/conversation_entity.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/repositories/i_messaging_repository.dart';
import '../datasources/messaging_remote_data_source.dart';

class MessagingRepositoryImpl implements IMessagingRepository {
  final MessagingRemoteDataSource remoteDataSource;
  MessagingRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<ConversationEntity>>> getConversations() async {
    try {
      final result = await remoteDataSource.getConversations();
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<MessageEntity>>> getMessages(String conversationId) async {
    try {
      final result = await remoteDataSource.getMessages(conversationId);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, MessageEntity>> sendMessage({
    required String conversationId,
    String? text,
    String? attachmentType,
    String? attachmentId,
    String? attachmentTitle,
    String? attachmentThumb,
  }) async {
    try {
      final result = await remoteDataSource.sendMessage(
        conversationId: conversationId,
        text: text,
        attachmentType: attachmentType,
        attachmentId: attachmentId,
        attachmentTitle: attachmentTitle,
        attachmentThumb: attachmentThumb,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> startConversation(String otherUserId) async {
    try {
      final result = await remoteDataSource.startConversation(otherUserId);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> markAsRead(String conversationId) async {
    try {
      final result = await remoteDataSource.markAsRead(conversationId);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
