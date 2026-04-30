import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/message_request_entity.dart';
import '../repositories/i_messaging_repository.dart';

class GetMessageRequestsUseCase implements UseCase<List<MessageRequestEntity>, NoParams> {
  final IMessagingRepository repository;
  GetMessageRequestsUseCase(this.repository);

  @override
  Future<Either<Failure, List<MessageRequestEntity>>> call(NoParams _) =>
      repository.getMessageRequests();
}
