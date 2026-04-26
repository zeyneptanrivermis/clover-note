import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/conversation_entity.dart';
import '../repositories/i_messaging_repository.dart';

class GetConversationsUseCase implements UseCase<List<ConversationEntity>, NoParams> {
  final IMessagingRepository repository;
  GetConversationsUseCase(this.repository);

  @override
  Future<Either<Failure, List<ConversationEntity>>> call(NoParams params) =>
      repository.getConversations();
}
