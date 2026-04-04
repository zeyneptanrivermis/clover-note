import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:mobile/features/notes/domain/models/create_note_request.dart';
import 'package:mobile/features/notes/domain/repositories/note_repository.dart';
import 'package:mobile/features/notes/data/repositories/note_repository_impl.dart';
import 'package:mobile/core/services/activity_service.dart';

class NoteController {
  final INoteRepository _repository = NoteRepositoryImpl();
  final ActivityService _activityService = ActivityService();

  Future<File?> pickNoteFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'txt', 'png', 'jpg'],
    );

    if (result != null) {
      return File(result.files.single.path!);
    }
    return null;
  }

  Future<bool> createNote({
    String? repositoryId,
    required String title,
    required File file,
    List<String>? tagIds,
    required int visibility,
  }) async {
    final request = CreateNoteRequest(
      repositoryId: repositoryId,
      title: title,
      file: file,
      tagIds: tagIds,
      visibility: visibility,
    );

    final success = await _repository.createNote(request);
    
    // Başarılıysa aktiviteyi kaydet
    if (success) {
      _activityService.addNoteUploadActivity(title);
    }
    
    return success;
  }
}








