import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/i_community_repository.dart';

class CancelCommunityInvitationUseCase implements UseCase<bool, String> {
  final ICommunityRepository repository;

  CancelCommunityInvitationUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(String params) async {
    return await repository.cancelInvitation(params);
  }
}
