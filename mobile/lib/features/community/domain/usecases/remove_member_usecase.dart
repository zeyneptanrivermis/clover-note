import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/i_community_repository.dart';

class RemoveCommunityMemberParams {
  final String communityId;
  final String userId;

  RemoveCommunityMemberParams({
    required this.communityId,
    required this.userId,
  });
}

class RemoveCommunityMemberUseCase implements UseCase<bool, RemoveCommunityMemberParams> {
  final ICommunityRepository repository;

  RemoveCommunityMemberUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(RemoveCommunityMemberParams params) async {
    return await repository.removeMember(params.communityId, params.userId);
  }
}
