import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/i_community_repository.dart';

class DeleteCommunityUseCase implements UseCase<bool, String> {
  final ICommunityRepository repository;

  DeleteCommunityUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(String params) async {
    return await repository.deleteCommunity(params);
  }
}
