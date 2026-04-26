import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/i_community_repository.dart';

class UpdateCommunityParams {
  final String id;
  final String? name;
  final String? description;
  final int? category;
  final int? visibility;
  final String? avatarUrl;
  final String? bannerUrl;

  const UpdateCommunityParams({
    required this.id,
    this.name,
    this.description,
    this.category,
    this.visibility,
    this.avatarUrl,
    this.bannerUrl,
  });
}

class UpdateCommunityUseCase implements UseCase<bool, UpdateCommunityParams> {
  final ICommunityRepository _repository;

  UpdateCommunityUseCase(this._repository);

  @override
  Future<Either<Failure, bool>> call(UpdateCommunityParams params) {
    return _repository.updateCommunity(
      id: params.id,
      name: params.name,
      description: params.description,
      category: params.category,
      visibility: params.visibility,
      avatarUrl: params.avatarUrl,
      bannerUrl: params.bannerUrl,
    );
  }
}
