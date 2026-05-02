import 'package:dio/dio.dart';
import '../../../../core/network/network.dart';
import '../models/note_model.dart';
import '../../domain/models/create_note_request.dart';
import '../../domain/models/update_note_request.dart';

abstract class NoteRemoteDataSource {
  Future<String?> createNote(CreateNoteRequest request);
  Future<List<NoteModel>> getNotes({String? repositoryId});
  Future<List<NoteModel>> getCommunityNotes(String communityId);
  Future<NoteModel?> getNoteById(String id);
  Future<bool> updateNote(String id, UpdateNoteRequest request);
  Future<bool> shareNote(String id, List<String> userIds);
}

class NoteRemoteDataSourceImpl implements NoteRemoteDataSource {
  final Dio _dio;

  NoteRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  @override
  Future<String?> createNote(CreateNoteRequest request) async {
    final Map<String, dynamic> map = {
      if (request.repositoryId != null) 'RepositoryId': request.repositoryId,
      'Title': request.title,
      if (request.description != null && request.description!.isNotEmpty)
        'Description': request.description,
      'Visibility': request.visibility.value,
      'File': request.file.bytes != null
          ? MultipartFile.fromBytes(request.file.bytes!, filename: request.file.name)
          : await MultipartFile.fromFile(request.file.path!, filename: request.file.name),
    };

    final formData = FormData.fromMap(map);

    if (request.tagIds != null && request.tagIds!.isNotEmpty) {
      for (var tagId in request.tagIds!) {
        formData.fields.add(MapEntry('TagIds', tagId));
      }
    }

    final response = await _dio.post(
      ApiEndpoints.createNote,
      data: formData,
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final body = response.data;
      if (body is Map) {
        return (body['data']?['id'] ?? body['id'])?.toString();
      }
    }
    return null;
  }

  @override
  Future<List<NoteModel>> getNotes({String? repositoryId}) async {
    final response = await _dio.get(
      ApiEndpoints.getNotes,
      queryParameters: repositoryId != null ? {'repositoryId': repositoryId} : null,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = 
          response.data is Map ? response.data['data'] ?? [] : response.data;
      return data.map((json) => NoteModel.fromJson(json)).toList();
    }
    return [];
  }

  @override
  Future<List<NoteModel>> getCommunityNotes(String communityId) async {
    final response = await _dio.get(ApiEndpoints.communityNotes(communityId));
    if (response.statusCode == 200) {
      final List<dynamic> data =
          response.data is Map ? response.data['data'] ?? [] : response.data;
      return data.map((json) => NoteModel.fromJson(json)).toList();
    }
    return [];
  }

  @override
  Future<NoteModel?> getNoteById(String id) async {
    final response = await _dio.get(ApiEndpoints.openNote(id));

    if (response.statusCode == 200) {
      final data = response.data is Map && response.data.containsKey('data') 
          ? response.data['data'] 
          : response.data;
      return NoteModel.fromJson(data);
    }
    return null;
  }

  @override
  Future<bool> updateNote(String id, UpdateNoteRequest request) async {
    final Map<String, dynamic> dataMap = request.toJson();
    
    if (request.file != null) {
      dataMap['File'] = request.file!.bytes != null 
          ? MultipartFile.fromBytes(request.file!.bytes!, filename: request.file!.name)
          : await MultipartFile.fromFile(request.file!.path!, filename: request.file!.name);
    }

    final formData = FormData.fromMap(dataMap);

    if (request.tagIds != null && request.tagIds!.isNotEmpty) {
      formData.fields.removeWhere((element) => element.key == 'TagIds');
      for (var tagId in request.tagIds!) {
        formData.fields.add(MapEntry('TagIds', tagId));
      }
    }

    final response = await _dio.put(
      ApiEndpoints.updateNote(id),
      data: formData,
    );

    return response.statusCode == 200;
  }

  @override
  Future<bool> shareNote(String id, List<String> userIds) async {
    final response = await _dio.post(
      ApiEndpoints.shareNote(id),
      data: {'userIds': userIds},
    );
    return response.statusCode == 200 || response.statusCode == 201;
  }
}
