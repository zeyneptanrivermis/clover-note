import 'package:dio/dio.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/enum_model.dart';

class EnumRepository {
  final Dio _dio = DioClient.instance.dio;

  Future<List<EnumModel>> getUniversities() async {
    final response = await _dio.get(ApiEndpoints.universities);
    return (response.data as List)
        .map((e) => EnumModel.fromJson(e))
        .toList();
  }

  Future<List<EnumModel>> getDepartments() async {
    final response = await _dio.get(ApiEndpoints.departments);
    return (response.data as List)
        .map((e) => EnumModel.fromJson(e))
        .toList();
  }

  Future<List<EnumModel>> getInterests() async {
    final response = await _dio.get(ApiEndpoints.interestsEnum);
    return (response.data as List)
        .map((e) => EnumModel.fromJson(e))
        .toList();
  }
}