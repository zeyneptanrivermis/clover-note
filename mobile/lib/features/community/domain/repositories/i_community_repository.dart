import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/community_entity.dart';
import '../entities/community_member_entity.dart';
import '../entities/community_invitation_entity.dart';
import '../entities/community_rule_entity.dart';

abstract class ICommunityRepository {
  // Communities
  Future<Either<Failure, List<CommunityEntity>>> getAllCommunities();
  Future<Either<Failure, CommunityEntity>> getCommunityById(String id);
  Future<Either<Failure, CommunityEntity>> createCommunity({
    required String name,
    required String description,
    required int category,
    required int visibility,
    String? avatarUrl,
    String? bannerUrl,
    String? storyUrl,
  });
  Future<Either<Failure, bool>> deleteCommunity(String id);
  Future<Either<Failure, bool>> joinCommunity(String id);
  Future<Either<Failure, bool>> leaveCommunity(String id);
  Future<Either<Failure, bool>> updateCommunity({
    required String id,
    String? name,
    String? description,
    int? category,
    int? visibility,
    String? avatarUrl,
    String? bannerUrl,
  });
  Future<Either<Failure, String>> uploadImage(String filePath);
  Future<Either<Failure, bool>> updateCommunityStory(String communityId, String storyUrl);

  // Invitations
  Future<Either<Failure, bool>> inviteUser({
    required String communityId,
    required String userId,
    required int role,
  });
  Future<Either<Failure, bool>> acceptInvitation(String invitationId);
  Future<Either<Failure, bool>> declineInvitation(String invitationId);
  Future<Either<Failure, List<CommunityInvitationEntity>>> getMyInvitations();
  Future<Either<Failure, bool>> cancelInvitation(String invitationId);

  // Rules
  Future<Either<Failure, List<CommunityRuleEntity>>> getCommunityRules(String communityId);
  Future<Either<Failure, bool>> updateCommunityRules({
    required String communityId,
    required List<Map<String, String>> rules,
  });

  // Members
  Future<Either<Failure, List<CommunityMemberEntity>>> getCommunityMembers(String communityId);
  Future<Either<Failure, bool>> changeMemberRole({
    required String communityId,
    required String userId,
    required int role,
  });
  Future<Either<Failure, bool>> removeMember(String communityId, String userId);
  Future<Either<Failure, bool>> banMember({
    required String communityId,
    required String userId,
    required String reason,
  });
  Future<Either<Failure, bool>> unbanMember(String communityId, String userId);
}
