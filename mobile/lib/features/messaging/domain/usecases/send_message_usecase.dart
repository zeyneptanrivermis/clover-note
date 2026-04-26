import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/message_entity.dart';
import '../repositories/i_messaging_repository.dart';

class SendMessageParams {
  final String conversationId;
  final String? text;
  final String? attachmentType;
  final String? attachmentId;
  final String? attachmentTitle;
  final String? attachmentThumb;

  SendMessageParams({
    required this.conversationId,
    this.text,
    this.attachmentType,
    this.attachmentId,
    this.attachmentTitle,
    this.attachmentThumb,
  });
}

class SendMessageUseCase implements UseCase<MessageEntity, SendMessageParams> {
  final IMessagingRepository repository;
  SendMessageUseCase(this.repository);

  @override
  Future<Either<Failure, MessageEntity>> call(SendMessageParams params) =>
      repository.sendMessage(
        conversationId: params.conversationId,
        text: params.text,
        attachmentType: params.attachmentType,
        attachmentId: params.attachmentId,
        attachmentTitle: params.attachmentTitle,
        attachmentThumb: params.attachmentThumb,
      );
}
