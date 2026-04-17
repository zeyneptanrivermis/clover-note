import 'package:mobile/core/enums/visibility_type.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../domain/models/create_note_request.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/models/update_note_request.dart';
import '../providers/note_provider.dart';
import 'package:mobile/core/services/activity_service.dart';

class NoteController {
  final WidgetRef _ref;
  final ActivityService _activityService = ActivityService();

  NoteController(this._ref);

  Future<PlatformFile?> pickNoteFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'txt', 'png', 'jpg'],
      withData: kIsWeb,
    );

    if (result != null) {
      return result.files.single;
    }
    return null;
  }

  Future<bool> createNote({
    String? repositoryId,
    required String title,
    required PlatformFile file,
    List<String>? tagIds,
    required VisibilityType visibility,
  }) async {
    final request = CreateNoteRequest(
      repositoryId: repositoryId,
      title: title,
      file: file,
      tagIds: tagIds,
      visibility: visibility,
    );

    final result = await _ref.read(noteProvider.notifier).createNote(request);
    
    if (result) {
      _activityService.addNoteUploadActivity(title);
    }
    
    return result;
  }

  Future<void> fetchNotes({String? repositoryId}) async {
    await _ref.read(noteProvider.notifier).fetchNotes(repositoryId: repositoryId);
  }

  Future<void> fetchNoteById(String id) async {
    await _ref.read(noteProvider.notifier).fetchNoteById(id);
  }

  Future<bool> updateNote(String id, UpdateNoteRequest request) async {
    return await _ref.read(noteProvider.notifier).updateNote(id, request);
  }
}
