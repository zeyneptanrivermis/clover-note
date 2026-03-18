import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile/core/network/api_endpoints.dart';
import 'package:mobile/core/network/dio_client.dart';
import 'package:mobile/core/network/interceptors/error_interceptor.dart';
import 'package:mobile/features/auth/data/models/enum_model.dart';
import 'package:mobile/features/profile/data/models/profile_model.dart';

class ProfileRepository {
  final Dio _dio;

  ProfileRepository() : _dio = DioClient.instance.dio;

  Future<ProfileModel> getProfile() async {
    final response = await _dio.get(ApiEndpoints.getProfile);
    final json = response.data as Map<String, dynamic>;
    if (json.containsKey('data') && json['data'] != null) {
      return ProfileModel.fromJson(json['data'] as Map<String, dynamic>);
    }
    return ProfileModel.fromJson(json);
  }

  Future<String> updateProfile(ProfileModel profile) async {
    final response = await _dio.put(
      ApiEndpoints.getProfile,
      data: {
        ...profile.toJson(),
        'interests': profile.interests,
      },
    );

    if (response.data != null && response.data['message'] != null) {
      return response.data['message'];
    }
    return 'Profil başarıyla güncellendi.';
  }

  Future<String> uploadAvatar(XFile file) async {
    final fileName = file.name;
    final bytes = await file.readAsBytes();
    
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: fileName),
    });

    final response = await _dio.post(ApiEndpoints.uploadAvatar, data: formData);
    final data = response.data as Map<String, dynamic>;

    if (data['succeeded'] == true && data['data'] != null) {
      return data['data'] as String;
    }
    throw ApiException(message: 'Avatar yükleme başarısız oldu.');
  }

  Future<String> updateInterests(List<int> interests) async {
    final response = await _dio.put(
      ApiEndpoints.updateInterests,
      data: {'interests': interests},
    );

    if (response.data != null && response.data['message'] != null) {
      return response.data['message'];
    }
    return 'İlgi alanları güncellendi.';
  }

  Future<List<int>> getInterests() async {
    final response = await _dio.get(ApiEndpoints.updateInterests);
    final json = response.data;
    if (json is Map<String, dynamic> && json.containsKey('data') && json['data'] != null) {
      return (json['data'] as List).cast<int>();
    }
    if (json is List) {
      return json.cast<int>();
    }
    return [];
  }

  Future<List<EnumModel>> getUniversities() async {
    final response = await _dio.get(ApiEndpoints.universities);
    return (response.data as List).map((e) => EnumModel.fromJson(e)).toList();
  }

  Future<List<EnumModel>> getDepartments() async {
    final response = await _dio.get(ApiEndpoints.departments);
    return (response.data as List).map((e) => EnumModel.fromJson(e)).toList();
  }
}
