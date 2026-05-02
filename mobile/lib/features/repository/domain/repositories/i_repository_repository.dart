import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/repository_entity.dart';
import '../entities/member_entity.dart';
import '../entities/invitation_entity.dart';
import '../models/create_repository_request.dart';
import '../models/update_repository_request.dart';
import '../models/create_invitation_request.dart';

abstract class IRepositoryRepository {
  // Repositories
  Future<Either<Failure, List<RepositoryEntity>>> getRepositories();
  Future<Either<Failure, List<RepositoryEntity>>> getUserRepositories(String userId);
  Future<Either<Failure, List<RepositoryEntity>>> getCommunityRepositories(String communityId);
  Future<Either<Failure, RepositoryEntity>> getRepository(String repositoryId);
  Future<Either<Failure, RepositoryEntity>> createRepository(CreateRepositoryRequest request);
  Future<Either<Failure, bool>> updateRepository(String repositoryId, UpdateRepositoryRequest request);
  Future<Either<Failure, bool>> deleteRepository(String repositoryId);
  Future<Either<Failure, bool>> attachNote(String repositoryId, String noteId);

  // Members
  Future<Either<Failure, List<MemberEntity>>> getMembers(String repositoryId);
  Future<Either<Failure, bool>> updateMemberRole(String repositoryId, String userId, int newRole);
  Future<Either<Failure, bool>> removeMember(String repositoryId, String userId);
  Future<Either<Failure, bool>> leaveRepository(String repositoryId);

  // Invitations
  Future<Either<Failure, List<InvitationEntity>>> getMyInvitations();
  Future<Either<Failure, List<InvitationEntity>>> getSentInvitations();
  Future<Either<Failure, bool>> sendInvitation(CreateInvitationRequest request);
  Future<Either<Failure, bool>> acceptInvitation(String invitationId);
  Future<Either<Failure, bool>> rejectInvitation(String invitationId);
  Future<Either<Failure, bool>> cancelInvitation(String invitationId);
}
