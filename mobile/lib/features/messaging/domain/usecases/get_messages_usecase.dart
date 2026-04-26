import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/message_entity.dart';
import '../repositories/i_messaging_repository.dart';

class GetMessagesUseCase implements UseCase<List<MessageEntity>, String> {
  final IMessagingRepository repository;
  GetMessagesUseCase(this.repository);

  @override
  Future<Either<Failure, List<MessageEntity>>> call(String conversationId) =>
      repository.getMessages(conversationId);
}
