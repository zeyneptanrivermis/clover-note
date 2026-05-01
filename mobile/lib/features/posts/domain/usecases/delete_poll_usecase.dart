import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/i_post_repository.dart';

class DeletePollUseCase implements UseCase<bool, String> {
  final IPostRepository repository;
  DeletePollUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(String params) =>
      repository.deletePoll(params);
}
