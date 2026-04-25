import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/i_community_repository.dart';

class InviteUserParams {
  final String communityId;
  final String userId;
  final int role;

  InviteUserParams({
    required this.communityId,
    required this.userId,
    required this.role,
  });
}

class InviteUserUseCase implements UseCase<bool, InviteUserParams> {
  final ICommunityRepository repository;

  InviteUserUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(InviteUserParams params) async {
    return await repository.inviteUser(
      communityId: params.communityId,
      userId: params.userId,
      role: params.role,
    );
  }
}
