import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/community_entity.dart';
import '../repositories/i_community_repository.dart';

class GetCommunitiesUseCase implements UseCase<List<CommunityEntity>, NoParams> {
  final ICommunityRepository repository;

  GetCommunitiesUseCase(this.repository);

  @override
  Future<Either<Failure, List<CommunityEntity>>> call(NoParams params) async {
    return await repository.getAllCommunities();
  }
}
