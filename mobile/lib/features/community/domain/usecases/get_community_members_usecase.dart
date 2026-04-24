import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/community_member_entity.dart';
import '../repositories/i_community_repository.dart';

class GetCommunityMembersUseCase implements UseCase<List<CommunityMemberEntity>, String> {
  final ICommunityRepository repository;

  GetCommunityMembersUseCase(this.repository);

  @override
  Future<Either<Failure, List<CommunityMemberEntity>>> call(String params) async {
    return await repository.getCommunityMembers(params);
  }
}
