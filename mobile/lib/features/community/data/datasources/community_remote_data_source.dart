import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import '../../../../core/network/api/api_endpoints.dart';
import '../models/community_model.dart';
import '../models/community_member_model.dart';
import '../models/community_invitation_model.dart';
import '../models/community_rule_model.dart';

abstract class CommunityRemoteDataSource {
  Future<List<CommunityModel>> getAllCommunities();
  Future<CommunityModel> getCommunityById(String id);
  Future<CommunityModel> createCommunity({
    required String name,
    required String description,
    required int category,
    required int visibility,
    String? avatarUrl,
    String? bannerUrl,
    String? storyUrl,
  });
  Future<bool> deleteCommunity(String id);
  Future<bool> joinCommunity(String id);
  Future<bool> leaveCommunity(String id);
  Future<bool> updateCommunity({
    required String id,
    String? name,
    String? description,
    int? category,
    int? visibility,
    String? avatarUrl,
    String? bannerUrl,
  });
  Future<String> uploadImage(String filePath);

  Future<bool> inviteUser({
    required String communityId,
    required String userId,
    required int role,
  });
  Future<bool> acceptInvitation(String invitationId);
  Future<bool> declineInvitation(String invitationId);
  Future<List<CommunityInvitationModel>> getMyInvitations();
  Future<bool> cancelInvitation(String invitationId);

  Future<List<CommunityMemberModel>> getCommunityMembers(String communityId);
  Future<bool> changeMemberRole({
    required String communityId,
    required String userId,
    required int role,
  });
  Future<bool> removeMember(String communityId, String userId);
  Future<bool> banMember({
    required String communityId,
    required String userId,
    required String reason,
  });
  Future<bool> unbanMember(String communityId, String userId);
  Future<bool> updateCommunityStory(String communityId, String storyUrl);
  Future<List<CommunityRuleModel>> getCommunityRules(String communityId);
  Future<bool> updateCommunityRules(String communityId, List<Map<String, String>> rules);
}

class CommunityRemoteDataSourceImpl implements CommunityRemoteDataSource {
  final Dio _dio;

  CommunityRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  dynamic _unwrap(Response response) {
    final data = response.data;
    if (data is Map<String, dynamic> && data.containsKey('data')) {
      return data['data'];
    }
    return data;
  }

  @override
  Future<List<CommunityModel>> getAllCommunities() async {
    final response = await _dio.get(ApiEndpoints.communities);
    final raw = _unwrap(response);
    final list = raw is List ? raw : [];
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => CommunityModel.fromJson(e))
        .toList();
  }

  @override
  Future<CommunityModel> getCommunityById(String id) async {
    final response = await _dio.get(ApiEndpoints.communityDetail(id));
    return CommunityModel.fromJson(_unwrap(response) as Map<String, dynamic>);
  }

  @override
  Future<CommunityModel> createCommunity({
    required String name,
    required String description,
    required int category,
    required int visibility,
    String? avatarUrl,
    String? bannerUrl,
    String? storyUrl,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.communities,
      data: {
        'name': name,
        'description': description,
        'category': category,
        'visibility': visibility,
        'avatarUrl': avatarUrl,
        'bannerUrl': bannerUrl,
        'storyUrl': storyUrl,
      },
    );
    // Backend returns Response<Guid> — fetch the full object by the returned ID
    final id = _unwrap(response).toString();
    return getCommunityById(id);
  }

  @override
  Future<bool> deleteCommunity(String id) async {
    final response = await _dio.delete(ApiEndpoints.communityDetail(id));
    return response.statusCode == 200;
  }

  @override
  Future<bool> updateCommunity({
    required String id,
    String? name,
    String? description,
    int? category,
    int? visibility,
    String? avatarUrl,
    String? bannerUrl,
  }) async {
    final response = await _dio.put(
      ApiEndpoints.updateCommunity(id),
      data: {
        if (name != null) 'name': name,
        if (description != null) 'description': description,
        if (category != null) 'category': category,
        if (visibility != null) 'visibility': visibility,
        if (avatarUrl != null) 'avatarUrl': avatarUrl,
        if (bannerUrl != null) 'bannerUrl': bannerUrl,
      },
    );
    return response.statusCode == 200;
  }

  @override
  Future<bool> joinCommunity(String id) async {
    final response = await _dio.post(ApiEndpoints.joinCommunity(id));
    return response.statusCode == 200;
  }

  @override
  Future<bool> leaveCommunity(String id) async {
    final response = await _dio.post(ApiEndpoints.leaveCommunity(id));
    return response.statusCode == 200;
  }

  @override
  Future<bool> inviteUser({
    required String communityId,
    required String userId,
    required int role,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.inviteToCommunity(communityId, userId),
      queryParameters: {'role': role},
    );
    return response.statusCode == 200 || response.statusCode == 201;
  }

  @override
  Future<bool> acceptInvitation(String invitationId) async {
    final response = await _dio.post(ApiEndpoints.acceptCommunityInvitation(invitationId));
    return response.statusCode == 200;
  }

  @override
  Future<bool> declineInvitation(String invitationId) async {
    final response = await _dio.post(ApiEndpoints.declineCommunityInvitation(invitationId));
    return response.statusCode == 200;
  }

  @override
  Future<List<CommunityInvitationModel>> getMyInvitations() async {
    final response = await _dio.get(ApiEndpoints.myCommunityInvitations);
    final raw = _unwrap(response);
    final list = raw is List ? raw : [];
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => CommunityInvitationModel.fromJson(e))
        .toList();
  }

  @override
  Future<bool> cancelInvitation(String invitationId) async {
    final response = await _dio.delete(ApiEndpoints.cancelCommunityInvitation(invitationId));
    return response.statusCode == 200;
  }

  @override
  Future<List<CommunityMemberModel>> getCommunityMembers(String communityId) async {
    final response = await _dio.get(ApiEndpoints.communityMembers(communityId));
    final raw = _unwrap(response);
    final list = raw is List ? raw : [];
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => CommunityMemberModel.fromJson(e))
        .toList();
  }

  @override
  Future<bool> changeMemberRole({
    required String communityId,
    required String userId,
    required int role,
  }) async {
    final response = await _dio.put(
      ApiEndpoints.changeCommunityMemberRole(communityId, userId),
      queryParameters: {'role': role},
    );
    return response.statusCode == 200;
  }

  @override
  Future<bool> removeMember(String communityId, String userId) async {
    final response = await _dio.delete(ApiEndpoints.removeCommunityMember(communityId, userId));
    return response.statusCode == 200;
  }

  @override
  Future<bool> banMember({
    required String communityId,
    required String userId,
    required String reason,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.banCommunityMember(communityId, userId),
      data: '"$reason"', // String body in ASP.NET Core often needs quotes or special handling
      options: Options(contentType: 'application/json'),
    );
    return response.statusCode == 200;
  }

  @override
  Future<bool> unbanMember(String communityId, String userId) async {
    final response = await _dio.post(ApiEndpoints.unbanCommunityMember(communityId, userId));
    return response.statusCode == 200;
  }

  @override
  Future<bool> updateCommunityStory(String communityId, String storyUrl) async {
    final response = await _dio.post(
      ApiEndpoints.communityStory(communityId),
      data: '"$storyUrl"',
      options: Options(contentType: 'application/json'),
    );
    return response.statusCode == 200;
  }

  @override
  Future<List<CommunityRuleModel>> getCommunityRules(String communityId) async {
    final response = await _dio.get(ApiEndpoints.communityRules(communityId));
    final raw = _unwrap(response);
    final list = raw is List ? raw : [];
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => CommunityRuleModel.fromJson(e))
        .toList();
  }

  @override
  Future<bool> updateCommunityRules(String communityId, List<Map<String, String>> rules) async {
    final response = await _dio.put(
      ApiEndpoints.communityRules(communityId),
      data: {'rules': rules},
    );
    return response.statusCode == 200;
  }

  @override
  Future<String> uploadImage(String filePath) async {
    try {
      print('--- Resim yükleme başlatıldı: $filePath');
      
      final XFile xFile = XFile(filePath);
      final bytes = await xFile.readAsBytes();
      
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(
          bytes,
          filename: xFile.name.isEmpty ? 'upload.jpg' : xFile.name,
        ),
      });
      
      final response = await _dio.post(
        ApiEndpoints.communityUpload,
        data: formData,
      );
      print('--- Sunucu yanıtı: ${response.data}');
      return _unwrap(response) as String;
    } catch (e) {
      print('--- Yükleme hatası (DataSource): $e');
      rethrow;
    }
  }
}
