import 'package:dio/dio.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/interceptors/error_interceptor.dart';
import '../../domain/entities/repository_entity.dart';
import '../../domain/entities/member_entity.dart';
import '../../domain/entities/invitation_entity.dart';
import '../../domain/models/create_repository_request.dart';
import '../../domain/models/update_repository_request.dart';
import '../../domain/models/create_invitation_request.dart';
import '../../domain/repositories/i_repository_repository.dart';
import '../datasources/repository_remote_data_source.dart';

class RepositoryRepositoryImpl implements IRepositoryRepository {
  final RepositoryRemoteDataSource _remoteDataSource;

  RepositoryRepositoryImpl({required RepositoryRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  Failure _handleError(Object e) {
    if (e is DioException && e.error is ApiException) {
      return ServerFailure((e.error as ApiException).message);
    }
    return ServerFailure(e.toString());
  }

  @override
  Future<Either<Failure, List<RepositoryEntity>>> getRepositories() async {
    try {
      final models = await _remoteDataSource.getRepositories();
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, List<RepositoryEntity>>> getUserRepositories(String userId) async {
    try {
      final models = await _remoteDataSource.getUserRepositories(userId);
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, List<RepositoryEntity>>> getCommunityRepositories(String communityId) async {
    try {
      final models = await _remoteDataSource.getCommunityRepositories(communityId);
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, RepositoryEntity>> getRepository(String repositoryId) async {
    try {
      final model = await _remoteDataSource.getRepository(repositoryId);
      return Right(model.toEntity());
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, RepositoryEntity>> createRepository(
      CreateRepositoryRequest request) async {
    try {
      final model = await _remoteDataSource.createRepository(request);
      return Right(model.toEntity());
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, bool>> updateRepository(
      String repositoryId, UpdateRepositoryRequest request) async {
    try {
      final result = await _remoteDataSource.updateRepository(repositoryId, request);
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteRepository(String repositoryId) async {
    try {
      final result = await _remoteDataSource.deleteRepository(repositoryId);
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, bool>> attachNote(
      String repositoryId, String noteId) async {
    try {
      final result = await _remoteDataSource.attachNote(repositoryId, noteId);
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, List<MemberEntity>>> getMembers(String repositoryId) async {
    try {
      final models = await _remoteDataSource.getMembers(repositoryId);
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, bool>> updateMemberRole(
      String repositoryId, String userId, int newRole) async {
    try {
      final result =
          await _remoteDataSource.updateMemberRole(repositoryId, userId, newRole);
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, bool>> removeMember(
      String repositoryId, String userId) async {
    try {
      final result = await _remoteDataSource.removeMember(repositoryId, userId);
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, bool>> leaveRepository(String repositoryId) async {
    try {
      final result = await _remoteDataSource.leaveRepository(repositoryId);
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, List<InvitationEntity>>> getMyInvitations() async {
    try {
      final models = await _remoteDataSource.getMyInvitations();
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, List<InvitationEntity>>> getSentInvitations() async {
    try {
      final models = await _remoteDataSource.getSentInvitations();
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, bool>> sendInvitation(
      CreateInvitationRequest request) async {
    try {
      final result = await _remoteDataSource.sendInvitation(request);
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
  Future<Either<Failure, bool>> rejectInvitation(String invitationId) async {
    try {
      final result = await _remoteDataSource.rejectInvitation(invitationId);
      return Right(result);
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
}
