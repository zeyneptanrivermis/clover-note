import 'package:dio/dio.dart';
import 'package:mobile/core/network/api_endpoints.dart';
import 'package:mobile/core/network/dio_client.dart';
import '../../domain/models/create_note_request.dart';
import '../../domain/repositories/note_repository.dart';

class NoteRepositoryImpl implements INoteRepository {
  final Dio _dio = DioClient.instance.dio;

  @override
  Future<bool> createNote(CreateNoteRequest request) async {
    try {
      final formData = FormData.fromMap({
        'RepositoryId': request.repositoryId,
        'Title': request.title,
        'Visibility': request.visibility,
        'File': await MultipartFile.fromFile(
          request.file.path,
          filename: request.file.path.split('/').last,
        ),
      });

      if (request.tagIds != null && request.tagIds!.isNotEmpty) {
        for (var tagId in request.tagIds!) {
          formData.fields.add(MapEntry('TagIds', tagId));
        }
      }

      final response = await _dio.post(
        ApiEndpoints.createNote,
        data: formData,
      );

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('[NoteRepository] Error creating note: $e');
      return false;
    }
  }
}
