import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/community_invitation_entity.dart';
import '../repositories/i_community_repository.dart';

class GetMyCommunityInvitationsUseCase implements UseCase<List<CommunityInvitationEntity>, NoParams> {
  final ICommunityRepository repository;

  GetMyCommunityInvitationsUseCase(this.repository);

  @override
  Future<Either<Failure, List<CommunityInvitationEntity>>> call(NoParams params) async {
    return await repository.getMyInvitations();
  }
}
