import 'package:dio/dio.dart';
import 'package:mobile/core/enums/paid_resource_type.dart';
import 'package:mobile/core/network/api/api_endpoints.dart';
import '../models/checkout_session_model.dart';
import '../models/paid_access_model.dart';
import '../models/pricing_model.dart';
import '../../domain/models/grant_access_request.dart';
import '../../domain/models/set_pricing_request.dart';

abstract class PaymentRemoteDataSource {
  Future<PricingModel> setPricing(SetPricingRequest request);
  Future<bool> deactivatePricing(PaidResourceType type, String resourceId);
  Future<PricingModel?> getPricing(PaidResourceType type, String resourceId);
  Future<CheckoutSessionModel> createCheckoutSession(
      PaidResourceType type, String resourceId, String successUrl, String cancelUrl);
  Future<bool> grantAccess(GrantAccessRequest request);
  Future<bool> revokeAccess(String accessId);
  Future<bool> verifySession(String sessionId);
  Future<List<PaidAccessModel>> getMyAccessList();
  Future<List<PaidAccessModel>> getResourceAccessList(
      PaidResourceType type, String resourceId);
}

class PaymentRemoteDataSourceImpl implements PaymentRemoteDataSource {
  final Dio _dio;

  PaymentRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  dynamic _unwrap(Response response) {
    final data = response.data;
    if (data is Map<String, dynamic> && data.containsKey('data')) {
      return data['data'];
    }
    return data;
  }

  @override
  Future<PricingModel> setPricing(SetPricingRequest request) async {
    final response = await _dio.post(
      ApiEndpoints.setPricing,
      data: request.toJson(),
    );
    return PricingModel.fromJson(_unwrap(response) as Map<String, dynamic>);
  }

  @override
  Future<bool> deactivatePricing(PaidResourceType type, String resourceId) async {
    final response = await _dio.post(
      ApiEndpoints.deactivatePricing(type.value, resourceId),
    );
    return response.statusCode == 200;
  }

  @override
  Future<PricingModel?> getPricing(PaidResourceType type, String resourceId) async {
    final response = await _dio.get(
      ApiEndpoints.getPricing(type.value, resourceId),
    );
    final raw = _unwrap(response);
    if (raw == null) return null;
    return PricingModel.fromJson(raw as Map<String, dynamic>);
  }

  @override
  Future<CheckoutSessionModel> createCheckoutSession(
      PaidResourceType type, String resourceId, String successUrl, String cancelUrl) async {
    final response = await _dio.post(
      ApiEndpoints.createCheckoutSession(type.value, resourceId, successUrl, cancelUrl),
    );
    return CheckoutSessionModel.fromJson(_unwrap(response) as Map<String, dynamic>);
  }

  @override
  Future<bool> grantAccess(GrantAccessRequest request) async {
    final response = await _dio.post(
      ApiEndpoints.grantAccess,
      data: request.toJson(),
    );
    return response.statusCode == 200 || response.statusCode == 201;
  }

  @override
  Future<bool> revokeAccess(String accessId) async {
    final response = await _dio.delete(ApiEndpoints.revokeAccess(accessId));
    return response.statusCode == 200;
  }

  @override
  Future<bool> verifySession(String sessionId) async {
    final response = await _dio.post(ApiEndpoints.verifySession(sessionId));
    return response.statusCode == 200;
  }

  @override
  Future<List<PaidAccessModel>> getMyAccessList() async {
    final response = await _dio.get(ApiEndpoints.myAccessList);
    final raw = _unwrap(response);
    final list = raw is List ? raw : [];
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => PaidAccessModel.fromJson(e))
        .toList();
  }

  @override
  Future<List<PaidAccessModel>> getResourceAccessList(
      PaidResourceType type, String resourceId) async {
    final response = await _dio.get(
      ApiEndpoints.resourceAccessList(type.value, resourceId),
    );
    final raw = _unwrap(response);
    final list = raw is List ? raw : [];
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => PaidAccessModel.fromJson(e))
        .toList();
  }
}
