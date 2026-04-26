import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/community_entity.dart';
import '../repositories/i_community_repository.dart';

class CreateCommunityParams {
  final String name;
  final String description;
  final int category;
  final int visibility;
  final String? avatarUrl;
  final String? bannerUrl;
  final String? storyUrl;

  CreateCommunityParams({
    required this.name,
    required this.description,
    required this.category,  // enum int değeri
    required this.visibility,
    this.avatarUrl,
    this.bannerUrl,
    this.storyUrl,
  });
}

class CreateCommunityUseCase implements UseCase<CommunityEntity, CreateCommunityParams> {
  final ICommunityRepository repository;

  CreateCommunityUseCase(this.repository);

  @override
  Future<Either<Failure, CommunityEntity>> call(CreateCommunityParams params) async {
    return await repository.createCommunity(
      name: params.name,
      description: params.description,
      category: params.category,
      visibility: params.visibility,
      avatarUrl: params.avatarUrl,
      bannerUrl: params.bannerUrl,
      storyUrl: params.storyUrl,
    );
  }
}
