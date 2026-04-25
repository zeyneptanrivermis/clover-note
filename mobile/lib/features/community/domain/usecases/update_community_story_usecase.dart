import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/i_community_repository.dart';

class UpdateCommunityStoryParams {
  final String communityId;
  final String storyUrl;

  UpdateCommunityStoryParams({required this.communityId, required this.storyUrl});
}

class UpdateCommunityStoryUseCase {
  final ICommunityRepository _repository;

  UpdateCommunityStoryUseCase(this._repository);

  Future<Either<Failure, bool>> call(UpdateCommunityStoryParams params) {
    return _repository.updateCommunityStory(params.communityId, params.storyUrl);
  }
}
