import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/i_community_repository.dart';

class LeaveCommunityUseCase implements UseCase<bool, String> {
  final ICommunityRepository repository;

  LeaveCommunityUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(String params) async {
    return await repository.leaveCommunity(params);
  }
}
