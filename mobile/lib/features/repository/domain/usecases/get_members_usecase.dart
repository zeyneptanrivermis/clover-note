import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/member_entity.dart';
import '../repositories/i_repository_repository.dart';

class GetMembersUseCase implements UseCase<List<MemberEntity>, String> {
  final IRepositoryRepository _repository;

  GetMembersUseCase(this._repository);

  @override
  Future<Either<Failure, List<MemberEntity>>> call(String repositoryId) {
    return _repository.getMembers(repositoryId);
  }
}
