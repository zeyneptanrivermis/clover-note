import 'package:dio/dio.dart';
import '../../../../core/network/api/api_endpoints.dart';
import '../../domain/models/create_repository_request.dart';
import '../../domain/models/update_repository_request.dart';
import '../../domain/models/create_invitation_request.dart';
import '../models/repository_model.dart';
import '../models/member_model.dart';
import '../models/invitation_model.dart';

abstract class RepositoryRemoteDataSource {
  Future<List<RepositoryModel>> getRepositories();
  Future<List<RepositoryModel>> getUserRepositories(String userId);
  Future<List<RepositoryModel>> getCommunityRepositories(String communityId);
  Future<RepositoryModel> getRepository(String repositoryId);
  Future<RepositoryModel> createRepository(CreateRepositoryRequest request);
  Future<bool> updateRepository(String repositoryId, UpdateRepositoryRequest request);
  Future<bool> deleteRepository(String repositoryId);
  Future<bool> attachNote(String repositoryId, String noteId);

  Future<List<MemberModel>> getMembers(String repositoryId);
  Future<bool> updateMemberRole(String repositoryId, String userId, int newRole);
  Future<bool> removeMember(String repositoryId, String userId);
  Future<bool> leaveRepository(String repositoryId);

  Future<List<InvitationModel>> getMyInvitations();
  Future<List<InvitationModel>> getSentInvitations();
  Future<bool> sendInvitation(CreateInvitationRequest request);
  Future<bool> acceptInvitation(String invitationId);
  Future<bool> rejectInvitation(String invitationId);
  Future<bool> cancelInvitation(String invitationId);
}

class RepositoryRemoteDataSourceImpl implements RepositoryRemoteDataSource {
  final Dio _dio;

  RepositoryRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  dynamic _unwrap(Response response) {
    final data = response.data;
    if (data is Map<String, dynamic> && data.containsKey('data')) {
      return data['data'];
    }
    return data;
  }

  @override
  Future<List<RepositoryModel>> getRepositories() async {
    final response = await _dio.get(ApiEndpoints.repositories);
    final raw = _unwrap(response);
    final list = raw is List ? raw : [];
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => RepositoryModel.fromJson(e))
        .toList();
  }

  @override
  Future<List<RepositoryModel>> getUserRepositories(String userId) async {
    final response = await _dio.get(ApiEndpoints.userRepositories(userId));
    final raw = _unwrap(response);
    final list = raw is List ? raw : [];
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => RepositoryModel.fromJson(e))
        .toList();
  }

  @override
  Future<List<RepositoryModel>> getCommunityRepositories(String communityId) async {
    final response = await _dio.get(ApiEndpoints.communityRepositories(communityId));
    final raw = _unwrap(response);
    final list = raw is List ? raw : [];
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => RepositoryModel.fromJson(e))
        .toList();
  }

  @override
  Future<RepositoryModel> getRepository(String repositoryId) async {
    final response =
        await _dio.get(ApiEndpoints.repositoryById(repositoryId));
    return RepositoryModel.fromJson(_unwrap(response) as Map<String, dynamic>);
  }

  @override
  Future<RepositoryModel> createRepository(
      CreateRepositoryRequest request) async {
    final response = await _dio.post(
      ApiEndpoints.repositories,
      data: request.toJson(),
    );
    return RepositoryModel.fromJson(_unwrap(response) as Map<String, dynamic>);
  }

  @override
  Future<bool> updateRepository(
      String repositoryId, UpdateRepositoryRequest request) async {
    final response = await _dio.put(
      ApiEndpoints.repositoryById(repositoryId),
      data: request.toJson(),
    );
    return response.statusCode == 200;
  }

  @override
  Future<bool> deleteRepository(String repositoryId) async {
    final response =
        await _dio.delete(ApiEndpoints.repositoryById(repositoryId));
    return response.statusCode == 200;
  }

  @override
  Future<bool> attachNote(String repositoryId, String noteId) async {
    final response = await _dio
        .post(ApiEndpoints.attachNoteToRepository(repositoryId, noteId));
    return response.statusCode == 200 || response.statusCode == 201;
  }

  @override
  Future<List<MemberModel>> getMembers(String repositoryId) async {
    final response =
        await _dio.get(ApiEndpoints.repositoryMembers(repositoryId));
    final raw = _unwrap(response);
    final list = raw is List ? raw : [];
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => MemberModel.fromJson(e))
        .toList();
  }

  @override
  Future<bool> updateMemberRole(
      String repositoryId, String userId, int newRole) async {
    final response = await _dio.put(
      ApiEndpoints.updateMemberRole(repositoryId, userId),
      data: {'newRole': newRole},
    );
    return response.statusCode == 200;
  }

  @override
  Future<bool> removeMember(String repositoryId, String userId) async {
    final response =
        await _dio.delete(ApiEndpoints.removeMember(repositoryId, userId));
    return response.statusCode == 200;
  }

  @override
  Future<bool> leaveRepository(String repositoryId) async {
    final response =
        await _dio.delete(ApiEndpoints.leaveRepository(repositoryId));
    return response.statusCode == 200;
  }

  @override
  Future<List<InvitationModel>> getMyInvitations() async {
    final response = await _dio.get(ApiEndpoints.myInvitations);
    final raw = _unwrap(response);
    final list = raw is List ? raw : [];
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => InvitationModel.fromJson(e))
        .toList();
  }

  @override
  Future<bool> sendInvitation(CreateInvitationRequest request) async {
    final response = await _dio.post(
      ApiEndpoints.createInvitation,
      data: request.toJson(),
    );
    return response.statusCode == 200 || response.statusCode == 201;
  }

  @override
  Future<List<InvitationModel>> getSentInvitations() async {
    final response = await _dio.get(ApiEndpoints.sentInvitations);
    final raw = _unwrap(response);
    final list = raw is List ? raw : [];
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => InvitationModel.fromJson(e))
        .toList();
  }

  @override
  Future<bool> acceptInvitation(String invitationId) async {
    final response =
        await _dio.put(ApiEndpoints.acceptInvitation(invitationId));
    return response.statusCode == 200;
  }

  @override
  Future<bool> rejectInvitation(String invitationId) async {
    final response =
        await _dio.put(ApiEndpoints.rejectInvitation(invitationId));
    return response.statusCode == 200;
  }

  @override
  Future<bool> cancelInvitation(String invitationId) async {
    final response =
        await _dio.delete(ApiEndpoints.cancelInvitation(invitationId));
    return response.statusCode == 200;
  }
}
