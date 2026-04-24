import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/i_community_repository.dart';

class UnbanMemberParams {
  final String communityId;
  final String userId;

  UnbanMemberParams({
    required this.communityId,
    required this.userId,
  });
}

class UnbanMemberUseCase implements UseCase<bool, UnbanMemberParams> {
  final ICommunityRepository repository;

  UnbanMemberUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(UnbanMemberParams params) async {
    return await repository.unbanMember(params.communityId, params.userId);
  }
}
