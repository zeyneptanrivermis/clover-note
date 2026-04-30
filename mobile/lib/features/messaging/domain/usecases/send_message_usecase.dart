import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/message_entity.dart';
import '../repositories/i_messaging_repository.dart';

class SendMessageParams {
  final String conversationId;
  final String? content;
  final int type;
  final String? sharedReferenceId;
  final String? replyToMessageId;

  SendMessageParams({
    required this.conversationId,
    this.content,
    this.type = 1,
    this.sharedReferenceId,
    this.replyToMessageId,
  });
}

class SendMessageUseCase implements UseCase<MessageEntity, SendMessageParams> {
  final IMessagingRepository repository;
  SendMessageUseCase(this.repository);

  @override
  Future<Either<Failure, MessageEntity>> call(SendMessageParams params) =>
      repository.sendMessage(
        conversationId: params.conversationId,
        content: params.content,
        type: params.type,
        sharedReferenceId: params.sharedReferenceId,
        replyToMessageId: params.replyToMessageId,
      );
}
