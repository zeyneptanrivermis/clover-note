import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/community_entity.dart';
import '../repositories/i_community_repository.dart';

class GetCommunityDetailUseCase implements UseCase<CommunityEntity, String> {
  final ICommunityRepository repository;

  GetCommunityDetailUseCase(this.repository);

  @override
  Future<Either<Failure, CommunityEntity>> call(String params) async {
    return await repository.getCommunityById(params);
  }
}
