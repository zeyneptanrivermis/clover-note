import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/i_community_repository.dart';

class BanMemberParams {
  final String communityId;
  final String userId;
  final String reason;

  BanMemberParams({
    required this.communityId,
    required this.userId,
    required this.reason,
  });
}

class BanMemberUseCase implements UseCase<bool, BanMemberParams> {
  final ICommunityRepository repository;

  BanMemberUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(BanMemberParams params) async {
    return await repository.banMember(
      communityId: params.communityId,
      userId: params.userId,
      reason: params.reason,
    );
  }
}
