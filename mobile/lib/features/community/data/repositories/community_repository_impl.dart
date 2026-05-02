import 'package:dio/dio.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/interceptors/error_interceptor.dart';
import '../../domain/entities/community_entity.dart';
import '../../domain/entities/community_member_entity.dart';
import '../../domain/entities/community_invitation_entity.dart';
import '../../domain/entities/community_rule_entity.dart';
import '../../domain/repositories/i_community_repository.dart';
import '../datasources/community_remote_data_source.dart';

class CommunityRepositoryImpl implements ICommunityRepository {
  final CommunityRemoteDataSource _remoteDataSource;

  CommunityRepositoryImpl({required CommunityRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  Failure _handleError(Object e) {
    if (e is DioException && e.error is ApiException) {
      return ServerFailure((e.error as ApiException).message);
    }
    return ServerFailure(e.toString());
  }

  @override
  Future<Either<Failure, List<CommunityEntity>>> getAllCommunities() async {
    try {
      final models = await _remoteDataSource.getAllCommunities();
      return Right(models);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, CommunityEntity>> getCommunityById(String id) async {
    try {
      final model = await _remoteDataSource.getCommunityById(id);
      return Right(model);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, CommunityEntity>> createCommunity({
    required String name,
    required String description,
    required int category,
    required int visibility,
    String? avatarUrl,
    String? bannerUrl,
    String? storyUrl,
  }) async {
    try {
      final model = await _remoteDataSource.createCommunity(
        name: name,
        description: description,
        category: category,
        visibility: visibility,
        avatarUrl: avatarUrl,
        bannerUrl: bannerUrl,
        storyUrl: storyUrl,
      );
      return Right(model);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteCommunity(String id) async {
    try {
      final result = await _remoteDataSource.deleteCommunity(id);
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, bool>> updateCommunity({
    required String id,
    String? name,
    String? description,
    int? category,
    int? visibility,
    String? avatarUrl,
    String? bannerUrl,
  }) async {
    try {
      final result = await _remoteDataSource.updateCommunity(
        id: id,
        name: name,
        description: description,
        category: category,
        visibility: visibility,
        avatarUrl: avatarUrl,
        bannerUrl: bannerUrl,
      );
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, bool>> joinCommunity(String id) async {
    try {
      final result = await _remoteDataSource.joinCommunity(id);
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, bool>> leaveCommunity(String id) async {
    try {
      final result = await _remoteDataSource.leaveCommunity(id);
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, bool>> inviteUser({
    required String communityId,
    required String userId,
    required int role,
  }) async {
    try {
      final result = await _remoteDataSource.inviteUser(
        communityId: communityId,
        userId: userId,
        role: role,
      );
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, bool>> acceptInvitation(String invitationId) async {
    try {
      final result = await _remoteDataSource.acceptInvitation(invitationId);
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, bool>> declineInvitation(String invitationId) async {
    try {
      final result = await _remoteDataSource.declineInvitation(invitationId);
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, List<CommunityInvitationEntity>>> getMyInvitations() async {
    try {
      final models = await _remoteDataSource.getMyInvitations();
      return Right(models);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, bool>> cancelInvitation(String invitationId) async {
    try {
      final result = await _remoteDataSource.cancelInvitation(invitationId);
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, List<CommunityMemberEntity>>> getCommunityMembers(String communityId) async {
    try {
      final models = await _remoteDataSource.getCommunityMembers(communityId);
      return Right(models);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, bool>> changeMemberRole({
    required String communityId,
    required String userId,
    required int role,
  }) async {
    try {
      final result = await _remoteDataSource.changeMemberRole(
        communityId: communityId,
        userId: userId,
        role: role,
      );
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, bool>> removeMember(String communityId, String userId) async {
    try {
      final result = await _remoteDataSource.removeMember(communityId, userId);
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, bool>> banMember({
    required String communityId,
    required String userId,
    required String reason,
  }) async {
    try {
      final result = await _remoteDataSource.banMember(
        communityId: communityId,
        userId: userId,
        reason: reason,
      );
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, bool>> unbanMember(String communityId, String userId) async {
    try {
      final result = await _remoteDataSource.unbanMember(communityId, userId);
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, List<CommunityRuleEntity>>> getCommunityRules(String communityId) async {
    try {
      final models = await _remoteDataSource.getCommunityRules(communityId);
      return Right(models);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, bool>> updateCommunityRules({
    required String communityId,
    required List<Map<String, String>> rules,
  }) async {
    try {
      final result = await _remoteDataSource.updateCommunityRules(communityId, rules);
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, String>> uploadImage(String filePath) async {
    try {
      final url = await _remoteDataSource.uploadImage(filePath);
      return Right(url);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, bool>> updateCommunityStory(String communityId, String storyUrl) async {
    try {
      final result = await _remoteDataSource.updateCommunityStory(communityId, storyUrl);
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }
}
