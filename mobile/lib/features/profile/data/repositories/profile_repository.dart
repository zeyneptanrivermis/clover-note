import 'package:dio/dio.dart';
import 'package:mobile/core/services/storage_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile/core/network/network.dart';
import 'package:mobile/core/network/interceptors/error_interceptor.dart';
import 'package:mobile/features/auth/data/models/enum_model.dart';
import 'package:mobile/features/profile/data/models/profile_model.dart';
import 'package:mobile/features/profile/data/models/streak_model.dart';
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

class ProfileRepository {
  final Dio _dio;

  ProfileRepository() : _dio = DioClient.instance.dio;

  Future<ProfileModel> getProfile({String? userId}) async {
    final endpoint = userId != null ? ApiEndpoints.userProfile(userId) : ApiEndpoints.getProfile;
    final response = await _dio.get(endpoint);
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
    
    final mimeType = lookupMimeType(fileName) ?? 'image/jpeg';
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(
        bytes,
        filename: fileName,
        contentType: MediaType.parse(mimeType),
      ),
    });

    final response = await _dio.post(ApiEndpoints.uploadAvatar, data: formData);
    final data = response.data as Map<String, dynamic>;

    final url = (data['data'] ?? data['Data'] ?? data['message'] ?? data['Message']) as String?;
    if (url != null && url.startsWith('http')) {
      return url;
    }
    
    if ((data['succeeded'] == true || data['Succeeded'] == true) && url != null) {
      return url;
    }
    throw ApiException(message: 'Avatar yükleme başarısız oldu.');
  }

  Future<String> uploadBanner(XFile file) async {
    final fileName = file.name;
    final bytes = await file.readAsBytes();

    final mimeType = lookupMimeType(fileName) ?? 'image/jpeg';
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(
        bytes,
        filename: fileName,
        contentType: MediaType.parse(mimeType),
      ),
    });

    final response = await _dio.post(ApiEndpoints.uploadBanner, data: formData);
    final data = response.data as Map<String, dynamic>;

    final url = (data['data'] ?? data['Data'] ?? data['message'] ?? data['Message']) as String?;
    if (url != null && url.startsWith('http')) return url;
    throw ApiException(message: 'Banner yükleme başarısız oldu.');
  }

  Future<List<String>> getDefaultAvatars() async {
    final response = await _dio.get(ApiEndpoints.defaultAvatars);
    final data = response.data;
    if (data is Map<String, dynamic> && data.containsKey('data')) {
      return (data['data'] as List).cast<String>();
    }
    return (data as List).cast<String>();
  }

  Future<String> setDefaultAvatar(String avatarUrl) async {
    final response = await _dio.post(
      ApiEndpoints.setDefaultAvatar,
      data: {'avatarUrl': avatarUrl},
    );
    final data = response.data as Map<String, dynamic>;
    if (data['succeeded'] == true || data['Succeeded'] == true) {
      return (data['data'] ?? data['Data'] ?? avatarUrl) as String;
    }
    throw ApiException(message: 'Avatar ayarlanırken hata oluştu.');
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
    final data = response.data;
    if (data is Map<String, dynamic> && data.containsKey('data')) {
      return (data['data'] as List).map((e) => EnumModel.fromJson(e)).toList();
    }
    return (data as List).map((e) => EnumModel.fromJson(e)).toList();
  }

  Future<List<EnumModel>> getDepartments() async {
    final response = await _dio.get(ApiEndpoints.departments);
    final data = response.data;
    if (data is Map<String, dynamic> && data.containsKey('data')) {
      return (data['data'] as List).map((e) => EnumModel.fromJson(e)).toList();
    }
    return (data as List).map((e) => EnumModel.fromJson(e)).toList();
  }

  Future<String> deleteAccount() async {
    final response = await _dio.delete(ApiEndpoints.deleteUser);
    final data = response.data as Map<String, dynamic>;

    if (data['succeeded'] == true || data['Succeeded'] == true) {
      return data['message'] ?? data['Message'] ?? 'Hesabınız silindi.';
    }
    throw ApiException(message: data['message'] ?? data['Message'] ?? 'Hesap silme başarısız oldu.');
  }

  Future<StreakModel?> getStreak({String? userId, int days = 90}) async {
    try {
      final endpoint = userId != null
          ? ApiEndpoints.userStreak(userId)
          : ApiEndpoints.myStreak;
      final response = await _dio.get(endpoint, queryParameters: {'days': days});
      final json = response.data as Map<String, dynamic>;
      final data = json['data'] ?? json;
      if (data is Map<String, dynamic>) return StreakModel.fromJson(data);
      return null;
    } catch (_) {
      return null;
    }
  }

  // Settings persistence
  Future<void> saveActivityTimelineVisibility(bool visible) async {
    await StorageService().write('show_activity_timeline', visible.toString());
  }

  Future<bool> getActivityTimelineVisibility() async {
    final val = await StorageService().read('show_activity_timeline');
    return val != 'false'; // Defaults to true
  }
}








