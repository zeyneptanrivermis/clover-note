import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../models/create_post_request.dart';
import '../repositories/i_post_repository.dart';

class VoteOnPollUseCase implements UseCase<bool, VotePollParams> {
  final IPostRepository repository;
  VoteOnPollUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(VotePollParams params) =>
      repository.voteOnPoll(params);
}

class ClosePollUseCase implements UseCase<bool, String> {
  final IPostRepository repository;
  ClosePollUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(String params) =>
      repository.closePoll(params);
}
