import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/i_community_repository.dart';

class ChangeMemberRoleParams {
  final String communityId;
  final String userId;
  final int role;

  ChangeMemberRoleParams({
    required this.communityId,
    required this.userId,
    required this.role,
  });
}

class ChangeMemberRoleUseCase implements UseCase<bool, ChangeMemberRoleParams> {
  final ICommunityRepository repository;

  ChangeMemberRoleUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(ChangeMemberRoleParams params) async {
    return await repository.changeMemberRole(
      communityId: params.communityId,
      userId: params.userId,
      role: params.role,
    );
  }
}
